;; title: AuthenticityScore
;; version: 1.0.0
;; summary: Social influence authenticity reputation oracle
;; description: Tracks follower genuineness, engagement metrics, and sponsored content transparency using immutable verification

;; constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-invalid-score (err u103))
(define-constant err-unauthorized (err u104))
(define-constant err-invalid-percentage (err u105))

;; Score range constants
(define-constant min-score u0)
(define-constant max-score u100)

;; data vars
(define-data-var oracle-fee uint u1000000) ;; Fee in microSTX for oracle verification

;; data maps

;; User authenticity profiles
(define-map user-profiles
    principal
    {
        authenticity-score: uint,
        follower-genuineness: uint,
        engagement-rate: uint,
        sponsored-content-ratio: uint,
        total-verifications: uint,
        last-updated: uint,
        is-verified: bool
    }
)

;; Verification records - immutable proof of authenticity checks
(define-map verification-records
    {user: principal, verification-id: uint}
    {
        verifier: principal,
        timestamp: uint,
        authenticity-score: uint,
        follower-count: uint,
        genuine-followers: uint,
        engagement-count: uint,
        total-posts: uint,
        sponsored-posts: uint,
        metadata-hash: (string-ascii 64)
    }
)

;; Track verification count per user
(define-map user-verification-count principal uint)

;; Authorized verifiers/oracles
(define-map authorized-verifiers principal bool)

;; Sponsored content disclosures
(define-map sponsored-disclosures
    {user: principal, content-id: (string-ascii 64)}
    {
        is-sponsored: bool,
        sponsor: (optional principal),
        disclosed-at: uint,
        verification-hash: (string-ascii 64)
    }
)

;; Engagement metrics tracking
(define-map engagement-metrics
    {user: principal, period: uint}
    {
        total-interactions: uint,
        organic-interactions: uint,
        bot-interactions: uint,
        authenticity-rating: uint
    }
)

;; public functions

;; Initialize or update user profile
(define-public (create-profile)
    (let
        (
            (caller tx-sender)
        )
        (asserts! (is-none (map-get? user-profiles caller)) err-already-exists)
        (ok (map-set user-profiles caller {
            authenticity-score: u50,
            follower-genuineness: u50,
            engagement-rate: u0,
            sponsored-content-ratio: u0,
            total-verifications: u0,
            last-updated: burn-block-height,
            is-verified: false
        }))
    )
)

;; Submit verification record (oracle/verifier only)
(define-public (submit-verification
    (user principal)
    (authenticity-score uint)
    (follower-count uint)
    (genuine-followers uint)
    (engagement-count uint)
    (total-posts uint)
    (sponsored-posts uint)
    (metadata-hash (string-ascii 64)))
    (let
        (
            (verifier tx-sender)
            (verification-id (default-to u0 (map-get? user-verification-count user)))
            (new-verification-id (+ verification-id u1))
        )
        ;; Verify caller is authorized
        (asserts! (default-to false (map-get? authorized-verifiers verifier)) err-unauthorized)

        ;; Validate score range
        (asserts! (and (>= authenticity-score min-score) (<= authenticity-score max-score)) err-invalid-score)

        ;; Store verification record
        (map-set verification-records
            {user: user, verification-id: new-verification-id}
            {
                verifier: verifier,
                timestamp: burn-block-height,
                authenticity-score: authenticity-score,
                follower-count: follower-count,
                genuine-followers: genuine-followers,
                engagement-count: engagement-count,
                total-posts: total-posts,
                sponsored-posts: sponsored-posts,
                metadata-hash: metadata-hash
            }
        )

        ;; Update verification count
        (map-set user-verification-count user new-verification-id)

        ;; Update user profile
        (match (map-get? user-profiles user)
            profile (update-profile-from-verification user profile authenticity-score
                genuine-followers follower-count engagement-count total-posts sponsored-posts)
            (ok true)
        )
    )
)

;; Disclose sponsored content
(define-public (disclose-sponsored-content
    (content-id (string-ascii 64))
    (sponsor (optional principal))
    (verification-hash (string-ascii 64)))
    (let
        (
            (user tx-sender)
        )
        (ok (map-set sponsored-disclosures
            {user: user, content-id: content-id}
            {
                is-sponsored: true,
                sponsor: sponsor,
                disclosed-at: burn-block-height,
                verification-hash: verification-hash
            }
        ))
    )
)

;; Record engagement metrics for a period
(define-public (record-engagement-metrics
    (user principal)
    (period uint)
    (total-interactions uint)
    (organic-interactions uint)
    (bot-interactions uint))
    (let
        (
            (verifier tx-sender)
            (authenticity-rating (calculate-engagement-authenticity organic-interactions total-interactions))
        )
        ;; Verify caller is authorized
        (asserts! (default-to false (map-get? authorized-verifiers verifier)) err-unauthorized)

        (ok (map-set engagement-metrics
            {user: user, period: period}
            {
                total-interactions: total-interactions,
                organic-interactions: organic-interactions,
                bot-interactions: bot-interactions,
                authenticity-rating: authenticity-rating
            }
        ))
    )
)

;; Admin: Authorize verifier
(define-public (authorize-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-verifiers verifier true))
    )
)

;; Admin: Revoke verifier
(define-public (revoke-verifier (verifier principal))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (map-set authorized-verifiers verifier false))
    )
)

;; Admin: Update oracle fee
(define-public (set-oracle-fee (new-fee uint))
    (begin
        (asserts! (is-eq tx-sender contract-owner) err-owner-only)
        (ok (var-set oracle-fee new-fee))
    )
)

;; read only functions

;; Get user profile
(define-read-only (get-user-profile (user principal))
    (ok (map-get? user-profiles user))
)

;; Get verification record
(define-read-only (get-verification-record (user principal) (verification-id uint))
    (ok (map-get? verification-records {user: user, verification-id: verification-id}))
)

;; Get total verifications for user
(define-read-only (get-verification-count (user principal))
    (ok (default-to u0 (map-get? user-verification-count user)))
)

;; Get sponsored content disclosure
(define-read-only (get-sponsored-disclosure (user principal) (content-id (string-ascii 64)))
    (ok (map-get? sponsored-disclosures {user: user, content-id: content-id}))
)

;; Get engagement metrics
(define-read-only (get-engagement-metrics (user principal) (period uint))
    (ok (map-get? engagement-metrics {user: user, period: period}))
)

;; Check if verifier is authorized
(define-read-only (is-authorized-verifier (verifier principal))
    (ok (default-to false (map-get? authorized-verifiers verifier)))
)

;; Get current oracle fee
(define-read-only (get-oracle-fee)
    (ok (var-get oracle-fee))
)

;; Calculate authenticity score based on multiple factors
(define-read-only (calculate-overall-authenticity
    (follower-genuineness uint)
    (engagement-rate uint)
    (sponsored-ratio uint))
    (let
        (
            ;; Weight: 50% follower genuineness, 30% engagement, 20% sponsored transparency
            (weighted-followers (/ (* follower-genuineness u50) u100))
            (weighted-engagement (/ (* engagement-rate u30) u100))
            (weighted-sponsored (/ (* (- u100 sponsored-ratio) u20) u100))
            (total-score (+ (+ weighted-followers weighted-engagement) weighted-sponsored))
        )
        (ok total-score)
    )
)

;; private functions

;; Update user profile from verification data
(define-private (update-profile-from-verification
    (user principal)
    (current-profile {authenticity-score: uint, follower-genuineness: uint, engagement-rate: uint,
                     sponsored-content-ratio: uint, total-verifications: uint, last-updated: uint, is-verified: bool})
    (new-authenticity uint)
    (genuine-followers uint)
    (total-followers uint)
    (engagement-count uint)
    (total-posts uint)
    (sponsored-posts uint))
    (let
        (
            (new-genuineness (if (> total-followers u0)
                (/ (* genuine-followers u100) total-followers)
                u0))
            (new-engagement (if (> total-posts u0)
                (/ (* engagement-count u100) total-posts)
                u0))
            (new-sponsored-ratio (if (> total-posts u0)
                (/ (* sponsored-posts u100) total-posts)
                u0))
            (new-verification-count (+ (get total-verifications current-profile) u1))
        )
        (ok (map-set user-profiles user {
            authenticity-score: new-authenticity,
            follower-genuineness: new-genuineness,
            engagement-rate: new-engagement,
            sponsored-content-ratio: new-sponsored-ratio,
            total-verifications: new-verification-count,
            last-updated: burn-block-height,
            is-verified: true
        }))
    )
)

;; Calculate engagement authenticity rating
(define-private (calculate-engagement-authenticity
    (organic uint)
    (total uint))
    (if (> total u0)
        (/ (* organic u100) total)
        u0
    )
)

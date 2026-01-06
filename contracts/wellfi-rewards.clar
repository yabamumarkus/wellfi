;; WellFi - Blockchain Health Rewards System
;; A decentralized platform incentivizing preventive healthcare through token rewards

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-insufficient-balance (err u105))
(define-constant err-activity-not-found (err u106))
(define-constant err-already-verified (err u107))
(define-constant err-milestone-not-found (err u108))
(define-constant err-milestone-not-achieved (err u109))
(define-constant err-provider-not-registered (err u110))
(define-constant err-paused (err u111))

;; Activity types
(define-constant activity-checkup u1)
(define-constant activity-screening u2)
(define-constant activity-vaccination u3)
(define-constant activity-exercise u4)
(define-constant activity-nutrition u5)
(define-constant activity-sleep u6)
(define-constant activity-meditation u7)
(define-constant activity-dental u8)

;; Reward amounts (in micro-tokens)
(define-constant base-reward-checkup u100)
(define-constant base-reward-screening u80)
(define-constant base-reward-vaccination u60)
(define-constant base-reward-exercise u20)
(define-constant base-reward-nutrition u15)
(define-constant base-reward-sleep u10)
(define-constant base-reward-meditation u25)
(define-constant base-reward-dental u70)

;; Milestone rewards
(define-constant milestone-reward-bronze u500)
(define-constant milestone-reward-silver u1500)
(define-constant milestone-reward-gold u3000)
(define-constant milestone-reward-platinum u5000)

;; Verification bonus multiplier (1.5x = 150)
(define-constant verification-bonus u150)

;; Data Variables
(define-data-var contract-paused bool false)
(define-data-var total-users uint u0)
(define-data-var total-activities uint u0)
(define-data-var total-rewards-distributed uint u0)
(define-data-var total-providers uint u0)

;; Data Maps

;; User profile storage
(define-map users
  principal
  {
    health-score: uint,
    total-activities: uint,
    total-rewards: uint,
    registration-block: uint,
    last-activity-block: uint,
    tier: uint,
    active: bool
  }
)

;; Activity records
(define-map activities
  uint
  {
    user: principal,
    activity-type: uint,
    timestamp: uint,
    verified: bool,
    verifier: (optional principal),
    reward-amount: uint,
    health-score-impact: int
  }
)

;; User activity IDs (to track user's activities)
(define-map user-activities
  { user: principal, index: uint }
  uint
)

;; Healthcare provider registry
(define-map providers
  principal
  {
    name: (string-ascii 50),
    registration-block: uint,
    verifications-count: uint,
    reputation-score: uint,
    active: bool
  }
)

;; Milestones tracking
(define-map milestones
  { user: principal, milestone-id: uint }
  {
    target: uint,
    current-progress: uint,
    achieved: bool,
    achievement-block: (optional uint),
    reward-claimed: bool
  }
)

;; User balances
(define-map balances
  principal
  uint
)

;; Read-only functions

(define-read-only (get-user-profile (user principal))
  (ok (map-get? users user))
)

(define-read-only (get-user-balance (user principal))
  (ok (default-to u0 (map-get? balances user)))
)

(define-read-only (get-activity (activity-id uint))
  (ok (map-get? activities activity-id))
)

(define-read-only (get-user-activity (user principal) (index uint))
  (ok (map-get? user-activities { user: user, index: index }))
)

(define-read-only (get-provider (provider principal))
  (ok (map-get? providers provider))
)

(define-read-only (get-milestone (user principal) (milestone-id uint))
  (ok (map-get? milestones { user: user, milestone-id: milestone-id }))
)

(define-read-only (get-contract-stats)
  (ok {
    total-users: (var-get total-users),
    total-activities: (var-get total-activities),
    total-rewards-distributed: (var-get total-rewards-distributed),
    total-providers: (var-get total-providers),
    paused: (var-get contract-paused)
  })
)

(define-read-only (calculate-tier-multiplier (health-score uint))
  (if (>= health-score u900)
    u250  ;; 2.5x for platinum tier
    (if (>= health-score u700)
      u200  ;; 2.0x for gold tier
      (if (>= health-score u500)
        u150  ;; 1.5x for silver tier
        u100  ;; 1.0x for bronze tier
      )
    )
  )
)

(define-read-only (get-base-reward (activity-type uint))
  (if (is-eq activity-type activity-checkup)
    (ok base-reward-checkup)
    (if (is-eq activity-type activity-screening)
      (ok base-reward-screening)
      (if (is-eq activity-type activity-vaccination)
        (ok base-reward-vaccination)
        (if (is-eq activity-type activity-exercise)
          (ok base-reward-exercise)
          (if (is-eq activity-type activity-nutrition)
            (ok base-reward-nutrition)
            (if (is-eq activity-type activity-sleep)
              (ok base-reward-sleep)
              (if (is-eq activity-type activity-meditation)
                (ok base-reward-meditation)
                (if (is-eq activity-type activity-dental)
                  (ok base-reward-dental)
                  err-invalid-input
                )
              )
            )
          )
        )
      )
    )
  )
)

;; Private functions

(define-private (calculate-health-score-impact (activity-type uint))
  (if (is-eq activity-type activity-checkup)
    15
    (if (is-eq activity-type activity-screening)
      12
      (if (is-eq activity-type activity-vaccination)
        10
        (if (is-eq activity-type activity-exercise)
          5
          (if (is-eq activity-type activity-nutrition)
            4
            (if (is-eq activity-type activity-sleep)
              3
              (if (is-eq activity-type activity-meditation)
                6
                (if (is-eq activity-type activity-dental)
                  8
                  0
                )
              )
            )
          )
        )
      )
    )
  )
)

(define-private (update-health-score (user principal) (impact int))
  (let
    (
      (user-data (unwrap! (map-get? users user) false))
      (current-score (get health-score user-data))
      (new-score (if (< impact 0)
                   (if (> current-score (to-uint (- 0 impact)))
                     (- current-score (to-uint (- 0 impact)))
                     u0)
                   (let ((sum (+ current-score (to-uint impact))))
                     (if (> sum u1000) u1000 sum))))
    )
    (map-set users user
      (merge user-data { health-score: new-score })
    )
    true
  )
)

;; Public functions

(define-public (register-user)
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? users caller)) err-already-exists)
    (asserts! (not (var-get contract-paused)) err-paused)
    
    (map-set users caller {
      health-score: u500,
      total-activities: u0,
      total-rewards: u0,
      registration-block: stacks-block-height,
      last-activity-block: stacks-block-height,
      tier: u1,
      active: true
    })
    
    (map-set balances caller u0)
    
    ;; Initialize default milestones
    (map-set milestones { user: caller, milestone-id: u1 }
      { target: u10, current-progress: u0, achieved: false, achievement-block: none, reward-claimed: false })
    (map-set milestones { user: caller, milestone-id: u2 }
      { target: u25, current-progress: u0, achieved: false, achievement-block: none, reward-claimed: false })
    (map-set milestones { user: caller, milestone-id: u3 }
      { target: u50, current-progress: u0, achieved: false, achievement-block: none, reward-claimed: false })
    (map-set milestones { user: caller, milestone-id: u4 }
      { target: u100, current-progress: u0, achieved: false, achievement-block: none, reward-claimed: false })
    
    (var-set total-users (+ (var-get total-users) u1))
    (ok true)
  )
)

(define-public (log-activity (activity-type uint))
  (let
    (
      (caller tx-sender)
      (user-data (unwrap! (map-get? users caller) err-not-found))
      (activity-id (var-get total-activities))
      (base-reward (unwrap! (get-base-reward activity-type) err-invalid-input))
      (tier-multiplier (calculate-tier-multiplier (get health-score user-data)))
      (reward-amount (/ (* base-reward tier-multiplier) u100))
      (score-impact (calculate-health-score-impact activity-type))
      (current-balance (default-to u0 (map-get? balances caller)))
      (user-activity-count (get total-activities user-data))
    )
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (get active user-data) err-unauthorized)
    (asserts! (or 
      (is-eq activity-type activity-checkup)
      (is-eq activity-type activity-screening)
      (is-eq activity-type activity-vaccination)
      (is-eq activity-type activity-exercise)
      (is-eq activity-type activity-nutrition)
      (is-eq activity-type activity-sleep)
      (is-eq activity-type activity-meditation)
      (is-eq activity-type activity-dental)
    ) err-invalid-input)
    
    ;; Record activity
    (map-set activities activity-id {
      user: caller,
      activity-type: activity-type,
      timestamp: stacks-block-height,
      verified: false,
      verifier: none,
      reward-amount: reward-amount,
      health-score-impact: score-impact
    })
    
    ;; Update user activity index
    (map-set user-activities { user: caller, index: user-activity-count } activity-id)
    
    ;; Update user profile
    (map-set users caller
      (merge user-data {
        total-activities: (+ user-activity-count u1),
        total-rewards: (+ (get total-rewards user-data) reward-amount),
        last-activity-block: stacks-block-height
      })
    )
    
    ;; Update health score
    (update-health-score caller score-impact)
    
    ;; Credit reward
    (map-set balances caller (+ current-balance reward-amount))
    
    ;; Update milestones
    (update-milestone-progress caller (+ user-activity-count u1))
    
    ;; Update contract stats
    (var-set total-activities (+ activity-id u1))
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) reward-amount))
    
    (ok { activity-id: activity-id, reward: reward-amount })
  )
)

(define-public (verify-activity (activity-id uint) (user principal))
  (let
    (
      (caller tx-sender)
      (provider-data (unwrap! (map-get? providers caller) err-provider-not-registered))
      (activity-data (unwrap! (map-get? activities activity-id) err-activity-not-found))
      (user-data (unwrap! (map-get? users user) err-not-found))
      (current-reward (get reward-amount activity-data))
      (bonus-reward (/ (* current-reward (- verification-bonus u100)) u100))
      (current-balance (default-to u0 (map-get? balances user)))
    )
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (get active provider-data) err-unauthorized)
    (asserts! (is-eq (get user activity-data) user) err-unauthorized)
    (asserts! (not (get verified activity-data)) err-already-verified)
    
    ;; Update activity as verified
    (map-set activities activity-id
      (merge activity-data {
        verified: true,
        verifier: (some caller),
        reward-amount: (+ current-reward bonus-reward)
      })
    )
    
    ;; Credit bonus reward
    (map-set balances user (+ current-balance bonus-reward))
    
    ;; Update user total rewards
    (map-set users user
      (merge user-data {
        total-rewards: (+ (get total-rewards user-data) bonus-reward)
      })
    )
    
    ;; Update provider stats
    (map-set providers caller
      (merge provider-data {
        verifications-count: (+ (get verifications-count provider-data) u1),
        reputation-score: (+ (get reputation-score provider-data) u10)
      })
    )
    
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) bonus-reward))
    
    (ok { verified: true, bonus-reward: bonus-reward })
  )
)

(define-public (register-provider (name (string-ascii 50)))
  (let
    (
      (caller tx-sender)
    )
    (asserts! (is-none (map-get? providers caller)) err-already-exists)
    (asserts! (not (var-get contract-paused)) err-paused)
    
    (map-set providers caller {
      name: name,
      registration-block: stacks-block-height,
      verifications-count: u0,
      reputation-score: u100,
      active: true
    })
    
    (var-set total-providers (+ (var-get total-providers) u1))
    (ok true)
  )
)

(define-public (claim-milestone-reward (milestone-id uint))
  (let
    (
      (caller tx-sender)
      (milestone-data (unwrap! (map-get? milestones { user: caller, milestone-id: milestone-id }) err-milestone-not-found))
      (reward-amount (if (is-eq milestone-id u1)
                       milestone-reward-bronze
                       (if (is-eq milestone-id u2)
                         milestone-reward-silver
                         (if (is-eq milestone-id u3)
                           milestone-reward-gold
                           milestone-reward-platinum))))
      (current-balance (default-to u0 (map-get? balances caller)))
      (user-data (unwrap! (map-get? users caller) err-not-found))
    )
    (asserts! (not (var-get contract-paused)) err-paused)
    (asserts! (get achieved milestone-data) err-milestone-not-achieved)
    (asserts! (not (get reward-claimed milestone-data)) err-already-exists)
    
    ;; Mark reward as claimed
    (map-set milestones { user: caller, milestone-id: milestone-id }
      (merge milestone-data { reward-claimed: true })
    )
    
    ;; Credit reward
    (map-set balances caller (+ current-balance reward-amount))
    
    ;; Update user stats
    (map-set users caller
      (merge user-data {
        total-rewards: (+ (get total-rewards user-data) reward-amount)
      })
    )
    
    (var-set total-rewards-distributed (+ (var-get total-rewards-distributed) reward-amount))
    
    (ok reward-amount)
  )
)

(define-private (update-milestone-progress (user principal) (new-activity-count uint))
  (begin
    ;; Check milestone 1 (10 activities)
    (let ((m1 (unwrap! (map-get? milestones { user: user, milestone-id: u1 }) false)))
      (if (and (>= new-activity-count (get target m1)) (not (get achieved m1)))
        (map-set milestones { user: user, milestone-id: u1 }
          (merge m1 { current-progress: new-activity-count, achieved: true, achievement-block: (some stacks-block-height) }))
        (map-set milestones { user: user, milestone-id: u1 }
          (merge m1 { current-progress: new-activity-count }))))
    
    ;; Check milestone 2 (25 activities)
    (let ((m2 (unwrap! (map-get? milestones { user: user, milestone-id: u2 }) false)))
      (if (and (>= new-activity-count (get target m2)) (not (get achieved m2)))
        (map-set milestones { user: user, milestone-id: u2 }
          (merge m2 { current-progress: new-activity-count, achieved: true, achievement-block: (some stacks-block-height) }))
        (map-set milestones { user: user, milestone-id: u2 }
          (merge m2 { current-progress: new-activity-count }))))
    
    ;; Check milestone 3 (50 activities)
    (let ((m3 (unwrap! (map-get? milestones { user: user, milestone-id: u3 }) false)))
      (if (and (>= new-activity-count (get target m3)) (not (get achieved m3)))
        (map-set milestones { user: user, milestone-id: u3 }
          (merge m3 { current-progress: new-activity-count, achieved: true, achievement-block: (some stacks-block-height) }))
        (map-set milestones { user: user, milestone-id: u3 }
          (merge m3 { current-progress: new-activity-count }))))
    
    ;; Check milestone 4 (100 activities)
    (let ((m4 (unwrap! (map-get? milestones { user: user, milestone-id: u4 }) false)))
      (if (and (>= new-activity-count (get target m4)) (not (get achieved m4)))
        (map-set milestones { user: user, milestone-id: u4 }
          (merge m4 { current-progress: new-activity-count, achieved: true, achievement-block: (some stacks-block-height) }))
        (map-set milestones { user: user, milestone-id: u4 }
          (merge m4 { current-progress: new-activity-count }))))
    
    true
  )
)

;; Admin functions

(define-public (pause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused true)
    (ok true)
  )
)

(define-public (unpause-contract)
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (var-set contract-paused false)
    (ok true)
  )
)

(define-public (deactivate-user (user principal))
  (let
    (
      (user-data (unwrap! (map-get? users user) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set users user (merge user-data { active: false }))
    (ok true)
  )
)

(define-public (deactivate-provider (provider principal))
  (let
    (
      (provider-data (unwrap! (map-get? providers provider) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set providers provider (merge provider-data { active: false }))
    (ok true)
  )
)

(define-public (reactivate-user (user principal))
  (let
    (
      (user-data (unwrap! (map-get? users user) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set users user (merge user-data { active: true }))
    (ok true)
  )
)

(define-public (reactivate-provider (provider principal))
  (let
    (
      (provider-data (unwrap! (map-get? providers provider) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (map-set providers provider (merge provider-data { active: true }))
    (ok true)
  )
)

;; title: wellfi-rewards
;; version:
;; summary:
;; description:

;; traits
;;

;; token definitions
;;

;; constants
;;

;; data vars
;;

;; data maps
;;

;; public functions
;;

;; read only functions
;;

;; private functions
;;


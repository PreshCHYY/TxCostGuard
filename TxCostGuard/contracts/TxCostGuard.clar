;; TxCostGuard - Smart Transaction Cost Management Contract
;; A decentralized cost monitoring and optimization platform for the Stacks blockchain

;; Constants
(define-constant contract-administrator tx-sender)
(define-constant err-restricted-access (err u300))
(define-constant err-invalid-cost (err u301))
(define-constant err-invalid-congestion (err u302))
(define-constant err-permission-denied (err u303))
(define-constant err-duplicate-entry (err u304))
(define-constant err-entry-not-found (err u305))

;; Data Variables
(define-data-var base-cost uint u1000) ;; Base cost in microSTX
(define-data-var congestion-factor uint u150) ;; 1.5x factor (150%)
(define-data-var monitor-count uint u0)

;; Data Maps
(define-map cost-metrics
  { block-number: uint }
  {
    slow: uint,
    normal: uint,
    fast: uint,
    congestion-level: uint,
    timestamp: uint
  }
)

(define-map network-monitors
  { monitor: principal }
  { active-status: bool, submission-count: uint }
)

(define-map user-config
  { user: principal }
  {
    max-cost: uint,
    auto-optimize: bool,
    preferred-tier: (string-ascii 10)
  }
)

(define-map transaction-registry
  { tx-hash: (buff 32) }
  {
    submitter: principal,
    suggested-cost: uint,
    tier: (string-ascii 10),
    submitted-at: uint,
    finalized: bool
  }
)

;; Read-only functions

(define-read-only (fetch-current-costs)
  (let ((block-num stacks-block-height))
    (default-to
      {
        slow: (var-get base-cost),
        normal: (* (var-get base-cost) u2),
        fast: (* (var-get base-cost) u3),
        congestion-level: u50,
        timestamp: u0
      }
      (map-get? cost-metrics { block-number: block-num })
    )
  )
)

(define-read-only (fetch-optimal-cost (tier (string-ascii 10)))
  (let ((costs (fetch-current-costs)))
    (if (is-eq tier "slow")
      (ok (get slow costs))
      (if (is-eq tier "normal")
        (ok (get normal costs))
        (if (is-eq tier "fast")
          (ok (get fast costs))
          (ok (get normal costs))
        )
      )
    )
  )
)

(define-read-only (fetch-user-config (user principal))
  (default-to
    {
      max-cost: u10000000,
      auto-optimize: false,
      preferred-tier: "normal"
    }
    (map-get? user-config { user: user })
  )
)

(define-read-only (estimate-total-cost (tier (string-ascii 10)) (complexity uint))
  (let ((cost (unwrap! (fetch-optimal-cost tier) (err u0))))
    (ok (* cost complexity))
  )
)

(define-read-only (fetch-congestion-level)
  (ok (get congestion-level (fetch-current-costs)))
)

(define-read-only (verify-monitor (address principal))
  (match (map-get? network-monitors { monitor: address })
    monitor-data (ok (get active-status monitor-data))
    (ok false)
  )
)

;; Public functions

(define-public (register-monitor)
  (let ((existing-monitor (map-get? network-monitors { monitor: tx-sender })))
    (asserts! (is-none existing-monitor) err-duplicate-entry)
    (map-set network-monitors
      { monitor: tx-sender }
      { active-status: true, submission-count: u0 }
    )
    (var-set monitor-count (+ (var-get monitor-count) u1))
    (ok true)
  )
)

(define-public (submit-cost-data 
    (slow-cost uint) 
    (normal-cost uint) 
    (fast-cost uint) 
    (congestion uint))
  (let ((monitor-data (unwrap! (map-get? network-monitors { monitor: tx-sender }) err-permission-denied)))
    (asserts! (get active-status monitor-data) err-permission-denied)
    (asserts! (and (> slow-cost u0) (> normal-cost slow-cost) (> fast-cost normal-cost)) err-invalid-cost)
    (asserts! (<= congestion u100) err-invalid-congestion)
    
    (map-set cost-metrics
      { block-number: stacks-block-height }
      {
        slow: slow-cost,
        normal: normal-cost,
        fast: fast-cost,
        congestion-level: congestion,
        timestamp: stacks-block-height
      }
    )
    
    (map-set network-monitors
      { monitor: tx-sender }
      { 
        active-status: true, 
        submission-count: (+ (get submission-count monitor-data) u1)
      }
    )
    (ok true)
  )
)

(define-public (update-user-config 
    (max-limit uint) 
    (optimize bool) 
    (tier (string-ascii 10)))
  (begin
    (map-set user-config
      { user: tx-sender }
      {
        max-cost: max-limit,
        auto-optimize: optimize,
        preferred-tier: tier
      }
    )
    (ok true)
  )
)

(define-public (register-transaction 
    (tx-hash (buff 32)) 
    (tier (string-ascii 10)))
  (let ((optimal-cost (unwrap! (fetch-optimal-cost tier) err-invalid-cost)))
    (map-set transaction-registry
      { tx-hash: tx-hash }
      {
        submitter: tx-sender,
        suggested-cost: optimal-cost,
        tier: tier,
        submitted-at: stacks-block-height,
        finalized: false
      }
    )
    (ok optimal-cost)
  )
)

(define-public (finalize-transaction (tx-hash (buff 32)))
  (let ((tx-data (unwrap! (map-get? transaction-registry { tx-hash: tx-hash }) err-entry-not-found)))
    (asserts! (is-eq (get submitter tx-data) tx-sender) err-permission-denied)
    (map-set transaction-registry
      { tx-hash: tx-hash }
      (merge tx-data { finalized: true })
    )
    (ok true)
  )
)

;; Admin functions

(define-public (modify-base-cost (new-cost uint))
  (begin
    (asserts! (is-eq tx-sender contract-administrator) err-restricted-access)
    (asserts! (> new-cost u0) err-invalid-cost)
    (var-set base-cost new-cost)
    (ok true)
  )
)

(define-public (modify-congestion-factor (new-factor uint))
  (begin
    (asserts! (is-eq tx-sender contract-administrator) err-restricted-access)
    (asserts! (> new-factor u100) err-invalid-cost)
    (var-set congestion-factor new-factor)
    (ok true)
  )
)

(define-public (deactivate-monitor (monitor principal))
  (begin
    (asserts! (is-eq tx-sender contract-administrator) err-restricted-access)
    (let ((monitor-data (unwrap! (map-get? network-monitors { monitor: monitor }) err-entry-not-found)))
      (map-set network-monitors
        { monitor: monitor }
        (merge monitor-data { active-status: false })
      )
      (ok true)
    )
  )
)
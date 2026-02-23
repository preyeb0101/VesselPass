;; VesselPass - Unified Compliance Credentials and Inspection Status
;; Smart contract for port authority clearance management

(define-constant OWNER tx-sender)
(define-constant ERR-NOT-AUTHORIZED (err u401))
(define-constant ERR-VESSEL-NOT-FOUND (err u404))
(define-constant ERR-INVALID-STATUS (err u400))
(define-constant ERR-DUPLICATE-VESSEL (err u409))

;; Inspection status enum: 0 = pending, 1 = passed, 2 = failed, 3 = cleared
(define-constant STATUS-PENDING u0)
(define-constant STATUS-PASSED u1)
(define-constant STATUS-FAILED u2)
(define-constant STATUS-CLEARED u3)

;; Vessel credentials structure
(define-map vessels
  { vessel-id: (string-ascii 32) }
  {
    owner: principal,
    name: (string-ascii 64),
    registration-number: (string-ascii 32),
    inspection-status: uint,
    compliance-score: uint,
    last-inspection: uint,
    credentials-expiry: uint,
    is-authorized: bool,
    created-at: uint
  }
)

;; Port authority records
(define-map port-authorities
  { authority-address: principal }
  {
    name: (string-ascii 64),
    jurisdiction: (string-ascii 64),
    is-active: bool,
    created-at: uint
  }
)

;; Inspection audit trail
(define-map inspection-records
  { vessel-id: (string-ascii 32), record-id: uint }
  {
    inspector: principal,
    inspection-date: uint,
    status: uint,
    notes: (string-ascii 256),
    compliance-items-checked: uint
  }
)

;; Counter for inspection records
(define-data-var inspection-record-counter uint u0)

;; Register a new port authority
(define-public (register-authority (authority principal) (name (string-ascii 64)) (jurisdiction (string-ascii 64)))
  (begin
    (asserts! (is-eq tx-sender OWNER) ERR-NOT-AUTHORIZED)
    (map-set port-authorities
      { authority-address: authority }
      {
        name: name,
        jurisdiction: jurisdiction,
        is-active: true,
        created-at: block-height
      }
    )
    (ok true)
  )
)

;; Register a new vessel
(define-public (register-vessel (vessel-id (string-ascii 32)) (name (string-ascii 64)) (registration-number (string-ascii 32)) (credentials-expiry uint))
  (begin
    (asserts! (is-none (map-get? vessels { vessel-id: vessel-id })) ERR-DUPLICATE-VESSEL)
    (map-set vessels
      { vessel-id: vessel-id }
      {
        owner: tx-sender,
        name: name,
        registration-number: registration-number,
        inspection-status: STATUS-PENDING,
        compliance-score: u0,
        last-inspection: u0,
        credentials-expiry: credentials-expiry,
        is-authorized: false,
        created-at: block-height
      }
    )
    (ok true)
  )
)

;; Submit inspection report and update vessel status
(define-public (submit-inspection (vessel-id (string-ascii 32)) (inspector principal) (status uint) (notes (string-ascii 256)) (compliance-score uint))
  (let
    (
      (vessel-opt (map-get? vessels { vessel-id: vessel-id }))
      (record-id (var-get inspection-record-counter))
    )
    (begin
      (asserts! (is-some vessel-opt) ERR-VESSEL-NOT-FOUND)
      (asserts! (and (>= status u0) (<= status u3)) ERR-INVALID-STATUS)
      (asserts! (is-some (map-get? port-authorities { authority-address: inspector })) ERR-NOT-AUTHORIZED)

      ;; Update vessel record
      (map-set vessels
        { vessel-id: vessel-id }
        (merge
          (unwrap-panic vessel-opt)
          {
            inspection-status: status,
            compliance-score: compliance-score,
            last-inspection: block-height,
            is-authorized: (is-eq status STATUS-CLEARED)
          }
        )
      )

      ;; Record inspection in audit trail
      (map-set inspection-records
        { vessel-id: vessel-id, record-id: record-id }
        {
          inspector: inspector,
          inspection-date: block-height,
          status: status,
          notes: notes,
          compliance-items-checked: compliance-score
        }
      )

      ;; Increment record counter
      (var-set inspection-record-counter (+ record-id u1))
      (ok true)
    )
  )
)

;; Clear vessel for port entry
(define-public (clear-vessel (vessel-id (string-ascii 32)))
  (let
    (
      (vessel-opt (map-get? vessels { vessel-id: vessel-id }))
    )
    (begin
      (asserts! (is-some vessel-opt) ERR-VESSEL-NOT-FOUND)
      (asserts! (is-some (map-get? port-authorities { authority-address: tx-sender })) ERR-NOT-AUTHORIZED)

      (map-set vessels
        { vessel-id: vessel-id }
        (merge
          (unwrap-panic vessel-opt)
          {
            inspection-status: STATUS-CLEARED,
            is-authorized: true
          }
        )
      )
      (ok true)
    )
  )
)

;; Revoke vessel authorization
(define-public (revoke-authorization (vessel-id (string-ascii 32)))
  (let
    (
      (vessel-opt (map-get? vessels { vessel-id: vessel-id }))
    )
    (begin
      (asserts! (is-some vessel-opt) ERR-VESSEL-NOT-FOUND)
      (asserts! (is-some (map-get? port-authorities { authority-address: tx-sender })) ERR-NOT-AUTHORIZED)

      (map-set vessels
        { vessel-id: vessel-id }
        (merge
          (unwrap-panic vessel-opt)
          {
            inspection-status: STATUS-FAILED,
            is-authorized: false
          }
        )
      )
      (ok true)
    )
  )
)

;; Read-only: Get vessel details
(define-read-only (get-vessel (vessel-id (string-ascii 32)))
  (map-get? vessels { vessel-id: vessel-id })
)

;; Read-only: Check if vessel is authorized
(define-read-only (is-vessel-authorized (vessel-id (string-ascii 32)))
  (let
    (
      (vessel-opt (map-get? vessels { vessel-id: vessel-id }))
    )
    (if (is-some vessel-opt)
      (ok (get is-authorized (unwrap-panic vessel-opt)))
      ERR-VESSEL-NOT-FOUND
    )
  )
)

;; Read-only: Get vessel compliance score
(define-read-only (get-compliance-score (vessel-id (string-ascii 32)))
  (let
    (
      (vessel-opt (map-get? vessels { vessel-id: vessel-id }))
    )
    (if (is-some vessel-opt)
      (ok (get compliance-score (unwrap-panic vessel-opt)))
      ERR-VESSEL-NOT-FOUND
    )
  )
)

;; Read-only: Get inspection record
(define-read-only (get-inspection-record (vessel-id (string-ascii 32)) (record-id uint))
  (map-get? inspection-records { vessel-id: vessel-id, record-id: record-id })
)

;; Read-only: Get port authority info
(define-read-only (get-authority (authority principal))
  (map-get? port-authorities { authority-address: authority })
)

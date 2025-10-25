;; Maintenance Logger Smart Contract
;; Manages vehicle service history, mileage tracking, recall monitoring, and document storage

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-unauthorized (err u102))
(define-constant err-already-exists (err u103))
(define-constant err-invalid-input (err u104))
(define-constant err-invalid-mileage (err u105))

;; Service types
(define-constant SERVICE-OIL-CHANGE u1)
(define-constant SERVICE-TIRE-ROTATION u2)
(define-constant SERVICE-BRAKE-SERVICE u3)
(define-constant SERVICE-INSPECTION u4)
(define-constant SERVICE-REPAIR u5)
(define-constant SERVICE-OTHER u6)

;; Recall status
(define-constant RECALL-OPEN u1)
(define-constant RECALL-COMPLETED u2)
(define-constant RECALL-NOT-APPLICABLE u3)

;; Data Variables
(define-data-var vehicle-nonce uint u0)
(define-data-var service-nonce uint u0)
(define-data-var recall-nonce uint u0)
(define-data-var document-nonce uint u0)

;; Data Maps

;; Vehicle registry
(define-map vehicles
  { vehicle-id: uint }
  {
    owner: principal,
    vin: (string-ascii 17),
    make: (string-ascii 32),
    model: (string-ascii 32),
    year: uint,
    registration-date: uint,
    current-mileage: uint,
    last-service-date: (optional uint),
    health-score: uint
  }
)

;; Service records
(define-map service-records
  { service-id: uint }
  {
    vehicle-id: uint,
    service-type: uint,
    service-date: uint,
    mileage: uint,
    cost: uint,
    service-provider: (string-ascii 128),
    description: (string-ascii 256),
    parts-replaced: (optional (string-ascii 256)),
    next-service-mileage: (optional uint),
    performed-by: principal
  }
)

;; Mileage logs
(define-map mileage-logs
  { vehicle-id: uint, log-date: uint }
  {
    mileage: uint,
    recorded-by: principal,
    notes: (optional (string-ascii 128))
  }
)

;; Recall notices
(define-map recalls
  { recall-id: uint }
  {
    vehicle-id: uint,
    recall-number: (string-ascii 64),
    issue-date: uint,
    description: (string-ascii 512),
    severity: uint,
    status: uint,
    completion-date: (optional uint),
    service-center: (optional (string-ascii 128))
  }
)

;; Document storage
(define-map documents
  { document-id: uint }
  {
    vehicle-id: uint,
    document-type: (string-ascii 64),
    document-hash: (buff 32),
    upload-date: uint,
    uploaded-by: principal,
    description: (string-ascii 256),
    related-service-id: (optional uint)
  }
)

;; Service providers
(define-map service-providers
  { provider: principal }
  {
    name: (string-ascii 128),
    authorized: bool,
    specialties: (string-ascii 256)
  }
)

;; Vehicle ownership mapping
(define-map owner-vehicles
  { owner: principal, vehicle-id: uint }
  { active: bool }
)

;; Read-only functions

(define-read-only (get-vehicle (vehicle-id uint))
  (map-get? vehicles { vehicle-id: vehicle-id })
)

(define-read-only (get-service-record (service-id uint))
  (map-get? service-records { service-id: service-id })
)

(define-read-only (get-mileage-log (vehicle-id uint) (log-date uint))
  (map-get? mileage-logs { vehicle-id: vehicle-id, log-date: log-date })
)

(define-read-only (get-recall (recall-id uint))
  (map-get? recalls { recall-id: recall-id })
)

(define-read-only (get-document (document-id uint))
  (map-get? documents { document-id: document-id })
)

(define-read-only (is-authorized-provider (provider principal))
  (default-to false (get authorized (map-get? service-providers { provider: provider })))
)

(define-read-only (get-vehicle-count)
  (var-get vehicle-nonce)
)

(define-read-only (get-service-count)
  (var-get service-nonce)
)

(define-read-only (owns-vehicle (owner principal) (vehicle-id uint))
  (default-to false (get active (map-get? owner-vehicles { owner: owner, vehicle-id: vehicle-id })))
)

;; Private functions

(define-private (calculate-health-score (mileage uint) (service-count uint) (last-service-age uint))
  (let
    (
      (mileage-score (if (< mileage u100000) u40 (if (< mileage u200000) u25 u10)))
      (service-score (if (> service-count u10) u30 (* service-count u3)))
      (recency-score (if (< last-service-age u180) u30 (if (< last-service-age u365) u20 u5)))
    )
    (+ mileage-score (+ service-score recency-score))
  )
)

;; Public functions

;; Authorize service provider (owner only)
(define-public (authorize-provider (provider principal) (name (string-ascii 128)) (specialties (string-ascii 256)))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set service-providers
      { provider: provider }
      { name: name, authorized: true, specialties: specialties }
    ))
  )
)

;; Register new vehicle
(define-public (register-vehicle
  (vin (string-ascii 17))
  (make (string-ascii 32))
  (model (string-ascii 32))
  (year uint)
  (initial-mileage uint))
  (let
    (
      (vehicle-id (+ (var-get vehicle-nonce) u1))
    )
    (asserts! (> year u1900) err-invalid-input)
    (asserts! (< year u2100) err-invalid-input)
    (map-set vehicles
      { vehicle-id: vehicle-id }
      {
        owner: tx-sender,
        vin: vin,
        make: make,
        model: model,
        year: year,
        registration-date: stacks-block-height,
        current-mileage: initial-mileage,
        last-service-date: none,
        health-score: u100
      }
    )
    (map-set owner-vehicles
      { owner: tx-sender, vehicle-id: vehicle-id }
      { active: true }
    )
    (var-set vehicle-nonce vehicle-id)
    (ok vehicle-id)
  )
)

;; Record service
(define-public (record-service
  (vehicle-id uint)
  (service-type uint)
  (mileage uint)
  (cost uint)
  (service-provider (string-ascii 128))
  (description (string-ascii 256))
  (parts-replaced (optional (string-ascii 256)))
  (next-service-mileage (optional uint)))
  (let
    (
      (service-id (+ (var-get service-nonce) u1))
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get owner vehicle)) (is-authorized-provider tx-sender)) err-unauthorized)
    (asserts! (>= mileage (get current-mileage vehicle)) err-invalid-mileage)
    (map-set service-records
      { service-id: service-id }
      {
        vehicle-id: vehicle-id,
        service-type: service-type,
        service-date: stacks-block-height,
        mileage: mileage,
        cost: cost,
        service-provider: service-provider,
        description: description,
        parts-replaced: parts-replaced,
        next-service-mileage: next-service-mileage,
        performed-by: tx-sender
      }
    )
    (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle {
        current-mileage: mileage,
        last-service-date: (some stacks-block-height)
      })
    )
    (var-set service-nonce service-id)
    (ok service-id)
  )
)

;; Update mileage
(define-public (update-mileage (vehicle-id uint) (new-mileage uint) (notes (optional (string-ascii 128))))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender (get owner vehicle)) err-unauthorized)
    (asserts! (>= new-mileage (get current-mileage vehicle)) err-invalid-mileage)
    (map-set mileage-logs
      { vehicle-id: vehicle-id, log-date: stacks-block-height }
      { mileage: new-mileage, recorded-by: tx-sender, notes: notes }
    )
    (ok (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { current-mileage: new-mileage })
    ))
  )
)

;; Add recall notice
(define-public (add-recall
  (vehicle-id uint)
  (recall-number (string-ascii 64))
  (description (string-ascii 512))
  (severity uint))
  (let
    (
      (recall-id (+ (var-get recall-nonce) u1))
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get owner vehicle)) (is-eq tx-sender contract-owner)) err-unauthorized)
    (map-set recalls
      { recall-id: recall-id }
      {
        vehicle-id: vehicle-id,
        recall-number: recall-number,
        issue-date: stacks-block-height,
        description: description,
        severity: severity,
        status: RECALL-OPEN,
        completion-date: none,
        service-center: none
      }
    )
    (var-set recall-nonce recall-id)
    (ok recall-id)
  )
)

;; Update recall status
(define-public (update-recall-status
  (recall-id uint)
  (status uint)
  (service-center (optional (string-ascii 128))))
  (let
    (
      (recall (unwrap! (map-get? recalls { recall-id: recall-id }) err-not-found))
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: (get vehicle-id recall) }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get owner vehicle)) (is-authorized-provider tx-sender)) err-unauthorized)
    (ok (map-set recalls
      { recall-id: recall-id }
      (merge recall {
        status: status,
        completion-date: (if (is-eq status RECALL-COMPLETED) (some stacks-block-height) none),
        service-center: service-center
      })
    ))
  )
)

;; Store document
(define-public (store-document
  (vehicle-id uint)
  (document-type (string-ascii 64))
  (document-hash (buff 32))
  (description (string-ascii 256))
  (related-service-id (optional uint)))
  (let
    (
      (document-id (+ (var-get document-nonce) u1))
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender (get owner vehicle)) (is-authorized-provider tx-sender)) err-unauthorized)
    (map-set documents
      { document-id: document-id }
      {
        vehicle-id: vehicle-id,
        document-type: document-type,
        document-hash: document-hash,
        upload-date: stacks-block-height,
        uploaded-by: tx-sender,
        description: description,
        related-service-id: related-service-id
      }
    )
    (var-set document-nonce document-id)
    (ok document-id)
  )
)

;; Update vehicle health score
(define-public (update-health-score (vehicle-id uint))
  (let
    (
      (vehicle (unwrap! (map-get? vehicles { vehicle-id: vehicle-id }) err-not-found))
      (service-count (var-get service-nonce))
      (last-service (default-to u0 (get last-service-date vehicle)))
      (service-age (- stacks-block-height last-service))
      (new-score (calculate-health-score (get current-mileage vehicle) service-count service-age))
    )
    (asserts! (is-eq tx-sender (get owner vehicle)) err-unauthorized)
    (ok (map-set vehicles
      { vehicle-id: vehicle-id }
      (merge vehicle { health-score: new-score })
    ))
  )
)

;; title: maintenance-logger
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


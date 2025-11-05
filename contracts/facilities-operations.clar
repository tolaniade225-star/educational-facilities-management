;; Educational Facilities Operations Management Contract

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))

;; Data Variables
(define-data-var facility-count uint u0)

;; Data Maps
(define-map facilities
  { facility-id: uint }
  {
    name: (string-ascii 100),
    location: (string-ascii 100),
    square-footage: uint,
    energy-rating: uint,
    manager: principal,
    active: bool
  }
)

(define-map maintenance-schedules
  { facility-id: uint, schedule-id: uint }
  {
    description: (string-ascii 200),
    scheduled-date: uint,
    priority: uint,
    completed: bool,
    assigned-to: principal
  }
)

(define-map safety-compliance
  { facility-id: uint, inspection-id: uint }
  {
    inspection-type: (string-ascii 50),
    inspection-date: uint,
    compliance-status: bool,
    inspector: principal,
    notes: (string-ascii 300)
  }
)

(define-map space-utilization
  { facility-id: uint, date: uint }
  {
    occupancy-rate: uint,
    capacity: uint,
    bookings: uint
  }
)

;; Read-only functions
(define-read-only (get-facility (facility-id uint))
  (map-get? facilities { facility-id: facility-id })
)

(define-read-only (get-maintenance-schedule (facility-id uint) (schedule-id uint))
  (map-get? maintenance-schedules { facility-id: facility-id, schedule-id: schedule-id })
)

(define-read-only (get-safety-inspection (facility-id uint) (inspection-id uint))
  (map-get? safety-compliance { facility-id: facility-id, inspection-id: inspection-id })
)

(define-read-only (get-utilization (facility-id uint) (date uint))
  (map-get? space-utilization { facility-id: facility-id, date: date })
)

(define-read-only (get-facility-count)
  (ok (var-get facility-count))
)

;; Public functions
(define-public (register-facility (name (string-ascii 100)) (location (string-ascii 100)) (square-footage uint) (energy-rating uint) (manager principal))
  (let
    (
      (new-facility-id (+ (var-get facility-count) u1))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (asserts! (is-none (map-get? facilities { facility-id: new-facility-id })) err-already-exists)
    (map-set facilities
      { facility-id: new-facility-id }
      {
        name: name,
        location: location,
        square-footage: square-footage,
        energy-rating: energy-rating,
        manager: manager,
        active: true
      }
    )
    (var-set facility-count new-facility-id)
    (ok new-facility-id)
  )
)

(define-public (schedule-maintenance (facility-id uint) (schedule-id uint) (description (string-ascii 200)) (scheduled-date uint) (priority uint) (assigned-to principal))
  (let
    (
      (facility (unwrap! (map-get? facilities { facility-id: facility-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get manager facility))) err-unauthorized)
    (ok (map-set maintenance-schedules
      { facility-id: facility-id, schedule-id: schedule-id }
      {
        description: description,
        scheduled-date: scheduled-date,
        priority: priority,
        completed: false,
        assigned-to: assigned-to
      }
    ))
  )
)

(define-public (complete-maintenance (facility-id uint) (schedule-id uint))
  (let
    (
      (facility (unwrap! (map-get? facilities { facility-id: facility-id }) err-not-found))
      (schedule (unwrap! (map-get? maintenance-schedules { facility-id: facility-id, schedule-id: schedule-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get manager facility)) (is-eq tx-sender (get assigned-to schedule))) err-unauthorized)
    (ok (map-set maintenance-schedules
      { facility-id: facility-id, schedule-id: schedule-id }
      (merge schedule { completed: true })
    ))
  )
)

(define-public (record-safety-inspection (facility-id uint) (inspection-id uint) (inspection-type (string-ascii 50)) (inspection-date uint) (compliance-status bool) (notes (string-ascii 300)))
  (let
    (
      (facility (unwrap! (map-get? facilities { facility-id: facility-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get manager facility))) err-unauthorized)
    (ok (map-set safety-compliance
      { facility-id: facility-id, inspection-id: inspection-id }
      {
        inspection-type: inspection-type,
        inspection-date: inspection-date,
        compliance-status: compliance-status,
        inspector: tx-sender,
        notes: notes
      }
    ))
  )
)

(define-public (update-space-utilization (facility-id uint) (date uint) (occupancy-rate uint) (capacity uint) (bookings uint))
  (let
    (
      (facility (unwrap! (map-get? facilities { facility-id: facility-id }) err-not-found))
    )
    (asserts! (or (is-eq tx-sender contract-owner) (is-eq tx-sender (get manager facility))) err-unauthorized)
    (ok (map-set space-utilization
      { facility-id: facility-id, date: date }
      {
        occupancy-rate: occupancy-rate,
        capacity: capacity,
        bookings: bookings
      }
    ))
  )
)

(define-public (update-facility-status (facility-id uint) (active bool))
  (let
    (
      (facility (unwrap! (map-get? facilities { facility-id: facility-id }) err-not-found))
    )
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set facilities
      { facility-id: facility-id }
      (merge facility { active: active })
    ))
  )
)


;; title: facilities-operations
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


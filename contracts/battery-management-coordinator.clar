;; Battery Management Coordinator Smart Contract
;; Manages industrial truck battery charging cycles, health monitoring, and maintenance scheduling

;; Constants
(define-constant contract-owner tx-sender)
(define-constant err-owner-only (err u100))
(define-constant err-not-found (err u101))
(define-constant err-already-exists (err u102))
(define-constant err-unauthorized (err u103))
(define-constant err-invalid-data (err u104))
(define-constant err-battery-in-use (err u105))

;; Battery status codes
(define-constant status-available u1)
(define-constant status-charging u2)
(define-constant status-in-use u3)
(define-constant status-maintenance u4)
(define-constant status-decommissioned u5)

;; Data Variables
(define-data-var battery-count uint u0)
(define-data-var cycle-count uint u0)
(define-data-var maintenance-count uint u0)
(define-data-var assignment-count uint u0)

;; Data Maps
(define-map batteries
  { battery-id: (string-ascii 50) }
  {
    battery-type: (string-ascii 50),
    voltage-rating: uint,
    amp-hour-capacity: uint,
    total-cycles: uint,
    health-percentage: uint,
    last-charge-date: uint,
    status: uint,
    registration-date: uint,
    registered-by: principal
  }
)

(define-map charging-cycles
  { cycle-id: uint }
  {
    battery-id: (string-ascii 50),
    start-time: uint,
    duration-minutes: uint,
    final-charge-percentage: uint,
    charging-type: (string-ascii 50),
    energy-consumed: uint,
    recorded-by: principal
  }
)

(define-map maintenance-schedules
  { schedule-id: uint }
  {
    battery-id: (string-ascii 50),
    maintenance-type: (string-ascii 100),
    cycle-interval: uint,
    last-completed: uint,
    next-due: uint,
    is-active: bool
  }
)

(define-map maintenance-records
  { maintenance-id: uint }
  {
    battery-id: (string-ascii 50),
    maintenance-type: (string-ascii 100),
    completion-date: uint,
    notes: (string-ascii 500),
    performed-by: principal
  }
)

(define-map battery-assignments
  { assignment-id: uint }
  {
    battery-id: (string-ascii 50),
    equipment-id: (string-ascii 50),
    assignment-date: uint,
    return-date: uint,
    operating-hours: uint,
    status: uint
  }
)

(define-map battery-health-history
  { battery-id: (string-ascii 50), timestamp: uint }
  {
    health-percentage: uint,
    capacity-remaining: uint,
    voltage-reading: uint,
    temperature: uint
  }
)

(define-map authorized-personnel
  { user: principal }
  { authorized: bool }
)

;; Authorization Functions
(define-public (add-authorized-personnel (user principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-personnel { user: user } { authorized: true }))
  )
)

(define-public (remove-authorized-personnel (user principal))
  (begin
    (asserts! (is-eq tx-sender contract-owner) err-owner-only)
    (ok (map-set authorized-personnel { user: user } { authorized: false }))
  )
)

(define-private (is-authorized (user principal))
  (or
    (is-eq user contract-owner)
    (default-to false (get authorized (map-get? authorized-personnel { user: user })))
  )
)

;; Battery Management Functions
(define-public (register-battery
  (battery-id (string-ascii 50))
  (battery-type (string-ascii 50))
  (voltage-rating uint)
  (amp-hour-capacity uint))
  (begin
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-none (map-get? batteries { battery-id: battery-id })) err-already-exists)
    (asserts! (> voltage-rating u0) err-invalid-data)
    (asserts! (> amp-hour-capacity u0) err-invalid-data)
    
    (map-set batteries
      { battery-id: battery-id }
      {
        battery-type: battery-type,
        voltage-rating: voltage-rating,
        amp-hour-capacity: amp-hour-capacity,
        total-cycles: u0,
        health-percentage: u100,
        last-charge-date: u0,
        status: status-available,
        registration-date: block-height,
        registered-by: tx-sender
      }
    )
    
    (var-set battery-count (+ (var-get battery-count) u1))
    (ok true)
  )
)

(define-public (update-battery-status
  (battery-id (string-ascii 50))
  (new-status uint))
  (let
    ((battery-data (unwrap! (map-get? batteries { battery-id: battery-id }) err-not-found)))
    
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (<= new-status status-decommissioned) err-invalid-data)
    
    (map-set batteries
      { battery-id: battery-id }
      (merge battery-data { status: new-status })
    )
    (ok true)
  )
)

;; Charging Cycle Functions
(define-public (record-charging-cycle
  (battery-id (string-ascii 50))
  (duration-minutes uint)
  (final-charge-percentage uint)
  (charging-type (string-ascii 50))
  (energy-consumed uint))
  (let
    (
      (cycle-id (+ (var-get cycle-count) u1))
      (battery-data (unwrap! (map-get? batteries { battery-id: battery-id }) err-not-found))
    )
    
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (<= final-charge-percentage u100) err-invalid-data)
    
    (map-set charging-cycles
      { cycle-id: cycle-id }
      {
        battery-id: battery-id,
        start-time: block-height,
        duration-minutes: duration-minutes,
        final-charge-percentage: final-charge-percentage,
        charging-type: charging-type,
        energy-consumed: energy-consumed,
        recorded-by: tx-sender
      }
    )
    
    (map-set batteries
      { battery-id: battery-id }
      (merge battery-data {
        total-cycles: (+ (get total-cycles battery-data) u1),
        last-charge-date: block-height,
        status: status-available
      })
    )
    
    (var-set cycle-count cycle-id)
    (ok cycle-id)
  )
)

;; Battery Health Functions
(define-public (update-battery-health
  (battery-id (string-ascii 50))
  (health-percentage uint)
  (capacity-remaining uint)
  (voltage-reading uint)
  (temperature uint))
  (let
    ((battery-data (unwrap! (map-get? batteries { battery-id: battery-id }) err-not-found)))
    
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (<= health-percentage u100) err-invalid-data)
    
    (map-set batteries
      { battery-id: battery-id }
      (merge battery-data { health-percentage: health-percentage })
    )
    
    (map-set battery-health-history
      { battery-id: battery-id, timestamp: block-height }
      {
        health-percentage: health-percentage,
        capacity-remaining: capacity-remaining,
        voltage-reading: voltage-reading,
        temperature: temperature
      }
    )
    (ok true)
  )
)

;; Maintenance Functions
(define-public (schedule-maintenance
  (battery-id (string-ascii 50))
  (maintenance-type (string-ascii 100))
  (cycle-interval uint))
  (let
    ((schedule-id (+ (var-get maintenance-count) u1)))
    
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-some (map-get? batteries { battery-id: battery-id })) err-not-found)
    
    (map-set maintenance-schedules
      { schedule-id: schedule-id }
      {
        battery-id: battery-id,
        maintenance-type: maintenance-type,
        cycle-interval: cycle-interval,
        last-completed: u0,
        next-due: (+ block-height cycle-interval),
        is-active: true
      }
    )
    
    (var-set maintenance-count schedule-id)
    (ok schedule-id)
  )
)

(define-public (complete-maintenance
  (schedule-id uint)
  (notes (string-ascii 500)))
  (let
    (
      (schedule-data (unwrap! (map-get? maintenance-schedules { schedule-id: schedule-id }) err-not-found))
      (battery-id (get battery-id schedule-data))
      (maintenance-id (+ (var-get maintenance-count) u1))
    )
    
    (asserts! (is-authorized tx-sender) err-unauthorized)
    
    (map-set maintenance-records
      { maintenance-id: maintenance-id }
      {
        battery-id: battery-id,
        maintenance-type: (get maintenance-type schedule-data),
        completion-date: block-height,
        notes: notes,
        performed-by: tx-sender
      }
    )
    
    (map-set maintenance-schedules
      { schedule-id: schedule-id }
      (merge schedule-data {
        last-completed: block-height,
        next-due: (+ block-height (get cycle-interval schedule-data))
      })
    )
    
    (ok maintenance-id)
  )
)

;; Assignment Functions
(define-public (assign-battery-to-equipment
  (battery-id (string-ascii 50))
  (equipment-id (string-ascii 50)))
  (let
    (
      (assignment-id (+ (var-get assignment-count) u1))
      (battery-data (unwrap! (map-get? batteries { battery-id: battery-id }) err-not-found))
    )
    
    (asserts! (is-authorized tx-sender) err-unauthorized)
    (asserts! (is-eq (get status battery-data) status-available) err-battery-in-use)
    
    (map-set battery-assignments
      { assignment-id: assignment-id }
      {
        battery-id: battery-id,
        equipment-id: equipment-id,
        assignment-date: block-height,
        return-date: u0,
        operating-hours: u0,
        status: status-in-use
      }
    )
    
    (map-set batteries
      { battery-id: battery-id }
      (merge battery-data { status: status-in-use })
    )
    
    (var-set assignment-count assignment-id)
    (ok assignment-id)
  )
)

(define-public (return-battery
  (assignment-id uint)
  (operating-hours uint))
  (let
    (
      (assignment-data (unwrap! (map-get? battery-assignments { assignment-id: assignment-id }) err-not-found))
      (battery-id (get battery-id assignment-data))
      (battery-data (unwrap! (map-get? batteries { battery-id: battery-id }) err-not-found))
    )
    
    (asserts! (is-authorized tx-sender) err-unauthorized)
    
    (map-set battery-assignments
      { assignment-id: assignment-id }
      (merge assignment-data {
        return-date: block-height,
        operating-hours: operating-hours,
        status: status-available
      })
    )
    
    (map-set batteries
      { battery-id: battery-id }
      (merge battery-data { status: status-available })
    )
    
    (ok true)
  )
)

;; Read-only Functions
(define-read-only (get-battery-info (battery-id (string-ascii 50)))
  (ok (map-get? batteries { battery-id: battery-id }))
)

(define-read-only (get-charging-cycle (cycle-id uint))
  (ok (map-get? charging-cycles { cycle-id: cycle-id }))
)

(define-read-only (get-maintenance-schedule (schedule-id uint))
  (ok (map-get? maintenance-schedules { schedule-id: schedule-id }))
)

(define-read-only (get-maintenance-record (maintenance-id uint))
  (ok (map-get? maintenance-records { maintenance-id: maintenance-id }))
)

(define-read-only (get-battery-assignment (assignment-id uint))
  (ok (map-get? battery-assignments { assignment-id: assignment-id }))
)

(define-read-only (get-battery-health-history (battery-id (string-ascii 50)) (timestamp uint))
  (ok (map-get? battery-health-history { battery-id: battery-id, timestamp: timestamp }))
)

(define-read-only (get-battery-count)
  (ok (var-get battery-count))
)

(define-read-only (get-cycle-count)
  (ok (var-get cycle-count))
)

(define-read-only (get-maintenance-count)
  (ok (var-get maintenance-count))
)

(define-read-only (get-assignment-count)
  (ok (var-get assignment-count))
)

(define-read-only (is-user-authorized (user principal))
  (ok (is-authorized user))
)


;; title: battery-management-coordinator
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


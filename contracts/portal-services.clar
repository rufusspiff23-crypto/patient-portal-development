;; Patient Portal Services
;; Manages appointments, test results, messaging, and payments

(define-data-var admin principal tx-sender)
(define-data-var appointment-counter uint u0)
(define-data-var message-counter uint u0)

(define-map patients
  { patient-id: principal }
  {
    name: (string-ascii 100),
    active: bool
  }
)

(define-map appointments
  { appointment-id: uint }
  {
    patient-id: principal,
    provider: (string-ascii 100),
    date: uint,
    status: (string-ascii 20)
  }
)

(define-map test-results
  { patient-id: principal, test-id: uint }
  {
    test-name: (string-ascii 100),
    result-date: uint,
    status: (string-ascii 20)
  }
)

(define-map messages
  { message-id: uint }
  {
    sender: principal,
    recipient: principal,
    subject: (string-ascii 100),
    timestamp: uint,
    read: bool
  }
)

(define-map payments
  { patient-id: principal, payment-id: uint }
  {
    amount: uint,
    description: (string-ascii 100),
    paid: bool,
    payment-date: (optional uint)
  }
)

(define-constant ERR-NOT-AUTHORIZED (err u100))
(define-constant ERR-NOT-FOUND (err u101))
(define-constant ERR-EXISTS (err u102))

(define-public (register-patient (patient-id principal) (name (string-ascii 100)))
  (begin
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (asserts! (is-none (map-get? patients { patient-id: patient-id })) ERR-EXISTS)
    (ok (map-set patients { patient-id: patient-id } { name: name, active: true }))
  )
)

(define-public (schedule-appointment (patient-id principal) (provider (string-ascii 100)) (date uint))
  (let
    (
      (patient (unwrap! (map-get? patients { patient-id: patient-id }) ERR-NOT-FOUND))
      (appointment-id (var-get appointment-counter))
    )
    (asserts! (or (is-eq tx-sender (var-get admin)) (is-eq tx-sender patient-id)) ERR-NOT-AUTHORIZED)
    (asserts! (get active patient) ERR-NOT-FOUND)
    (map-set appointments { appointment-id: appointment-id } { patient-id: patient-id, provider: provider, date: date, status: "scheduled" })
    (var-set appointment-counter (+ appointment-id u1))
    (ok appointment-id)
  )
)

(define-public (update-appointment-status (appointment-id uint) (new-status (string-ascii 20)))
  (let
    (
      (appointment (unwrap! (map-get? appointments { appointment-id: appointment-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (ok (map-set appointments { appointment-id: appointment-id } (merge appointment { status: new-status })))
  )
)

(define-public (post-test-result (patient-id principal) (test-id uint) (test-name (string-ascii 100)) (result-date uint) (status (string-ascii 20)))
  (let
    (
      (patient (unwrap! (map-get? patients { patient-id: patient-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (ok (map-set test-results { patient-id: patient-id, test-id: test-id } { test-name: test-name, result-date: result-date, status: status }))
  )
)

(define-public (send-message (recipient principal) (subject (string-ascii 100)) (timestamp uint))
  (let
    (
      (message-id (var-get message-counter))
    )
    (map-set messages { message-id: message-id } { sender: tx-sender, recipient: recipient, subject: subject, timestamp: timestamp, read: false })
    (var-set message-counter (+ message-id u1))
    (ok message-id)
  )
)

(define-public (mark-message-read (message-id uint))
  (let
    (
      (message (unwrap! (map-get? messages { message-id: message-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (get recipient message)) ERR-NOT-AUTHORIZED)
    (ok (map-set messages { message-id: message-id } (merge message { read: true })))
  )
)

(define-public (record-payment (patient-id principal) (payment-id uint) (amount uint) (description (string-ascii 100)))
  (let
    (
      (patient (unwrap! (map-get? patients { patient-id: patient-id }) ERR-NOT-FOUND))
    )
    (asserts! (is-eq tx-sender (var-get admin)) ERR-NOT-AUTHORIZED)
    (ok (map-set payments { patient-id: patient-id, payment-id: payment-id } { amount: amount, description: description, paid: false, payment-date: none }))
  )
)

(define-public (mark-payment-complete (patient-id principal) (payment-id uint) (payment-date uint))
  (let
    (
      (payment (unwrap! (map-get? payments { patient-id: patient-id, payment-id: payment-id }) ERR-NOT-FOUND))
    )
    (asserts! (or (is-eq tx-sender (var-get admin)) (is-eq tx-sender patient-id)) ERR-NOT-AUTHORIZED)
    (ok (map-set payments { patient-id: patient-id, payment-id: payment-id } (merge payment { paid: true, payment-date: (some payment-date) })))
  )
)

(define-read-only (get-patient (patient-id principal)) (ok (map-get? patients { patient-id: patient-id })))
(define-read-only (get-appointment (appointment-id uint)) (ok (map-get? appointments { appointment-id: appointment-id })))
(define-read-only (get-test-result (patient-id principal) (test-id uint)) (ok (map-get? test-results { patient-id: patient-id, test-id: test-id })))
(define-read-only (get-message (message-id uint)) (ok (map-get? messages { message-id: message-id })))
(define-read-only (get-payment (patient-id principal) (payment-id uint)) (ok (map-get? payments { patient-id: patient-id, payment-id: payment-id })))
(define-read-only (get-admin) (ok (var-get admin)))


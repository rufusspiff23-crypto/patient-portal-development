# Patient Portal Development

Digital health platform contract managing patient engagement through appointment scheduling, test result access, secure messaging, and payment processing.

Patients interact directly with the portal to schedule appointments or can have admin assistance. The system tracks appointment status from scheduled through completion. Test results are posted by admin and linked to patient accounts with timestamps and status indicators. Secure messaging between patients and providers includes read receipts and timestamp tracking.

Payment processing records bills with optional payment dates, allowing patients to view outstanding balances and mark payments as complete. The flexible authorization model lets both patients and admins handle certain operations like payment completion.

Using principals for patient identification ensures each user has cryptographic control over their portal account. Composite keys for test results and payments allow multiple records per patient while maintaining unique identification.

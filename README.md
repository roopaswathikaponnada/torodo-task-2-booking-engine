# Task 2: Booking Engine Bug Fixes

## Project Overview

This project focuses on identifying, debugging and fixing issues in the Khelbaadi slot booking application as part of the Torodo Full Stack Development Task 2.

The application allows users to view available sports slots, hold a slot temporarily, confirm bookings and release holds.

The main objective was to investigate reported booking engine complaints, implement reliable fixes and verify the application through automated tests and replay testing.

## Technologies Used

- JavaScript (Node.js)
- HTML
- CSS
- SQLite
- Git and GitHub
- Node.js Test Runner

## Bugs Identified and Fixed

### C2 – Saturday Late Booking Slot

**Problem:** The 23:00–00:00 slot was missing on Saturdays for venues with extended weekend closing hours.

**Fix:** Updated the slot availability logic to use the configured late closing time on applicable days.

### C3 – Incorrect Peak Pricing

**Problem:** Slots starting at 17:00 were incorrectly charged the off-peak price.

**Fix:** Updated the pricing condition so peak pricing begins at 17:00.

### C5 – Indian Phone Number Validation

**Problem:** Valid Indian phone numbers entered with different formats were not consistently accepted.

**Fix:** Updated phone number normalization to handle spaces, hyphens, country code (+91 or 91) and leading zero while validating the final ten-digit number.

## Additional Improvements

- Corrected weekend and special-date surcharge calculations.
- Improved IST-based date and time handling.
- Ensured expired holds no longer block slot availability.
- Added database-level protection against simultaneous bookings.
- Improved Indian currency formatting.
- Corrected expired hold confirmation responses.

## Installation and Setup

### Prerequisites

- Node.js 24 or later
- npm
- Git

### Steps

Clone the repository:

```bash
git clone https://github.com/roopaswathikaponnada/torodo-task-2-booking-engine.git
```

Navigate to the project folder:

```bash
cd torodo-task-2-booking-engine
```

Install dependencies:

```bash
npm install
```

## Running the Application

Start the application:

```bash
npm start
```

Open the application in your browser:

```text
http://localhost:3000
```

To run using the demo clock:

```bash
npm run demo
```

## Testing

Run the automated test suite:

```bash
npm test
```

**Latest test results:**

- Total tests: 39
- Passed: 39
- Failed: 0

## Replay Testing

Two replay datasets were used to verify booking engine behaviour.

### Replay – 28 November 2026

- Requests: 497
- Bookings: 111
- Booked value: ₹1,45,800
- Grid digest: `635f0cf2`
- Fingerprint: `43ce276db1`
- Expected response verification: Passed

### Replay – 5 December 2026

- Requests: 499
- Bookings: 98
- Booked value: ₹1,32,200
- Grid digest: `acaca68a`
- Fingerprint: `c81cc53bd3`

## Database Integrity

A new migration, `002_prevent_double_bookings.sql`, introduces a partial unique index to prevent multiple active or confirmed holds for the same slot.

This provides database-level protection against concurrent booking attempts.

## Git Commits

The repository includes separate commits for the three reported complaints:

1. `b3c907b` – Fix Saturday late booking slot (C2)
2. `eaa1292` – Fix peak pricing from 17:00 (C3)
3. `9cd3863` – Fix Indian phone number normalization (C5)

An additional commit contains the supporting application files, documentation and CI configuration.

## Screenshot Evidence

The following screenshots demonstrate the reported issues and their corrected behaviour.

### C2 – Saturday Late Booking Slot

**Before Fix – Saturday 23:00–00:00 slot missing**

![C2 Before Fix](screenshots/C2/C2-before.png)

**After Fix – Saturday 23:00–00:00 slot available**

![C2 After Fix](screenshots/C2/C2-after.png)

### C3 – Incorrect Peak Pricing

**Before Fix – 17:00 slot charged at off-peak price**

![C3 Before Fix](screenshots/C3/C3-before.png)

**After Fix – 17:00 slot charged at peak price**

![C3 After Fix](screenshots/C3/C3-after.png)

### C5 – Indian Phone Number Validation

**Before Fix – Valid Indian number with +91 rejected (reproduced baseline)**

![C5 Before Fix](screenshots/C5/C5-before.png)

**After Fix – Indian phone number accepted successfully**

![C5 After Fix](screenshots/C5/C5-after.png)

## Conclusion

This task provided practical experience in debugging a full-stack booking application, identifying root causes, implementing fixes, writing and executing automated tests, handling database concurrency and verifying application behaviour through replay testing.
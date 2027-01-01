# Bug Log

This document records the bugs identified during the Khelbaadi Turfs booking application task, their root causes, the fixes implemented, and the tests used to verify them.

| # | Complaint(s) | Symptom (what people saw) | Root cause (file, function, why it was wrong) | Fix | Test that proves it |
|---|---|---|---|---|---|
| 1 | C2 | The Saturday 23:00 booking slot was missing. | `src/slots.js`, `openHours()`: the function used the regular closing time instead of the configured late closing time. | Used the configured late closing time on late-close days. | `slots.test.js`: VN-C1 on a Saturday also has the late 23:00 slot. |
| 2 | C3 | The 17:00 slot was charged at the off-peak price. | `src/pricing.js`, `priceFor()`: the peak-price condition used `hour > 17`, excluding the 17:00 slot. | Changed the condition to `hour >= 17`. | `pricing.test.js`: weekday box cricket: off-peak before 17:00, peak from 17:00. |
| 3 | C5 | Valid Indian mobile numbers in different formats were not handled correctly. | `src/phone.js`, `normalisePhone()`: the original validation did not properly normalize supported Indian mobile number formats. | Added normalization for `+91`, `91`, and leading `0` formats, removed spaces and hyphens, and validated the remaining 10-digit number. | `holds.test.js`: one phone number may hold at most 2 slots at a time, however it is written; invalid phone numbers are refused with 400 INVALID_PHONE. |
| 4 | Pricing | Saturday slots did not include the required weekend surcharge. | `src/pricing.js`, `priceFor()`: weekend detection compared the weekday name returned by `weekdayOf()` with numeric values. | Changed weekend detection to compare against `'Sat'` and `'Sun'`. | `pricing.test.js`: Saturday adds Rs 200 to every slot; the late 23:00 slot on a Saturday costs Rs 1,200. |
| 5 | Pricing | Special dates and weekend surcharges needed to be applied correctly without charging the surcharge twice. | `src/pricing.js`, `priceFor()`: special dates needed to be checked using the date objects in `special-dates.json`, and weekend and special-date conditions needed to share one surcharge application. | Used the special-date object's `date` property and applied the surcharge only once when either condition was true. | `pricing.test.js`: a special date on a weekday adds Rs 200; a special date that is also a weekend adds Rs 200 only once. |
| 6 | Time and availability | Slot availability could be calculated incorrectly because of time-zone handling and expired holds. | `src/slots.js`, `slotStartMs()` and `gridFor()`: slot start times needed explicit IST interpretation, and expired active holds should not appear as unavailable. | Parsed slot start times using the explicit `+05:30` offset and excluded expired active holds from the availability query. | `holds.test.js`: when a hold expires, the slot is free again; a slot that starts in less than 60 minutes cannot be held; a slot that has already started cannot be held. |
| 7 | Concurrent bookings | Multiple users attempting to hold the same slot simultaneously could cause database constraint errors instead of receiving a proper booking response. | `src/holds.js`, `createHold()`: the application did not handle the database unique-constraint error raised when simultaneous requests attempted to insert the same slot. | Added error handling to convert SQLite error code 2067 into a 409 `SLOT_TAKEN` API error. Added a database unique partial index through a new migration to prevent duplicate active or confirmed holds. | `holds.test.js`: twenty people press Hold on the same slot at the same moment: exactly one wins. |
| 8 | Money formatting | Rupee amounts were not consistently displayed using the expected Indian number format. | `public/format.js`, `formatRupees()`: the original formatting did not correctly handle Indian digit grouping and paise display. | Used the `en-IN` locale with appropriate decimal-place handling. | `format.test.js`: paise are shown as rupees; large amounts use Indian grouping (lakh and crore); paise are shown only when they are not zero. |

## The migration I added

**File:** `db/migrations/002_prevent_double_bookings.sql`

**What it creates:**

The migration creates a partial unique index named `one_live_hold_per_slot` on the `holds` table.

It ensures that a slot cannot have more than one active or confirmed hold at the same time.

```sql
CREATE UNIQUE INDEX one_live_hold_per_slot
ON holds (slot_id)
WHERE status IN ('active', 'confirmed');
```

**Why a JavaScript check alone is not enough:**

A JavaScript availability check followed by a database insert is not sufficient when multiple users send booking requests simultaneously.

Two requests could both check that a slot is available before either request inserts its hold. This could result in duplicate bookings.

The database-level unique index prevents this race condition, even when requests arrive simultaneously or multiple server instances are running.

The application also handles the resulting SQLite constraint error and returns the appropriate `409 SLOT_TAKEN` response.

Migration `001_create_tables.sql` was left unchanged.

## Replay results

- **Self-check day 2026-11-28:**
  - Requests: 497
  - Bookings: 111
  - Booked value: ₹1,45,800
  - Grid digest: `635f0cf2`
  - Fingerprint: `43ce276db1`
  - Result: Every response matches what was expected.

- **Proof day 2026-12-05:**
  - Requests: 499
  - Bookings: 98
  - Booked value: ₹1,32,200
  - Grid digest: `acaca68a`
  - Fingerprint: `c81cc53bd3`

## One thing I learned

I learned that fixing a booking application requires more than correcting the visible issue. It is important to understand the root cause, handle edge cases involving time, pricing and validation, and maintain data integrity when multiple users access the system simultaneously.

I also learned the importance of automated testing, database constraints and replay testing in making an application reliable and preventing unexpected booking conflicts.
-- Prevent multiple active or confirmed holds for the same slot.
-- Expired active holds must be released by the application
-- before another hold is created.

CREATE UNIQUE INDEX one_live_hold_per_slot
ON holds (slot_id)
WHERE status IN ('active', 'confirmed');
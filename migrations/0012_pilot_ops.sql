ALTER TABLE restaurants ADD COLUMN hours TEXT;
ALTER TABLE restaurants ADD COLUMN support_contact TEXT;
ALTER TABLE restaurants ADD COLUMN payout_basis TEXT;

ALTER TABLE menu_items ADD COLUMN available BOOLEAN NOT NULL DEFAULT 1;

CREATE TABLE order_events (
    id TEXT PRIMARY KEY,
    order_id TEXT NOT NULL REFERENCES orders(id),
    status TEXT NOT NULL,
    actor_id TEXT REFERENCES users(id),
    note TEXT,
    created_at TEXT NOT NULL
);

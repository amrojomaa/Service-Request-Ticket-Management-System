CREATE TABLE users (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    email       VARCHAR(150) UNIQUE NOT NULL,
    password    VARCHAR(255) NOT NULL,
    role        VARCHAR(20)  NOT NULL
                CHECK (role IN ('user', 'admin', 'employee')),
    created_at  TIMESTAMP DEFAULT NOW()
);

CREATE TABLE ticket_statuses (
    id    SERIAL PRIMARY KEY,
    name  VARCHAR(50) UNIQUE NOT NULL
);

INSERT INTO ticket_statuses (name) VALUES
    ('Open'), ('In Progress'), ('Resolved'), ('Closed');

CREATE TABLE ticket_categories (
    id    SERIAL PRIMARY KEY,
    name  VARCHAR(100) UNIQUE NOT NULL
);

INSERT INTO ticket_categories (name) VALUES
    ('IT Support'), ('Maintenance'), ('HR'), ('General');

CREATE TABLE tickets (
    id                    SERIAL PRIMARY KEY,
    title                 VARCHAR(200) NOT NULL,
    description           TEXT,
    user_id               INTEGER REFERENCES users(id) ON DELETE SET NULL,
    assigned_employee_id  INTEGER REFERENCES users(id) ON DELETE SET NULL,
    assigned_by_admin_id  INTEGER REFERENCES users(id) ON DELETE SET NULL,
    status_id             INTEGER REFERENCES ticket_statuses(id) ON DELETE SET NULL,
    category_id           INTEGER REFERENCES ticket_categories(id) ON DELETE SET NULL,
    priority              VARCHAR(10)
                          CHECK (priority IN ('low', 'medium', 'high')),
    created_at            TIMESTAMP DEFAULT NOW(),
    updated_at            TIMESTAMP DEFAULT NOW()
);

CREATE TABLE ticket_replies (
    id          SERIAL PRIMARY KEY,
    ticket_id   INTEGER REFERENCES tickets(id) ON DELETE CASCADE,
    sender_id   INTEGER REFERENCES users(id) ON DELETE SET NULL,
    message     TEXT NOT NULL,
    created_at  TIMESTAMP DEFAULT NOW()
);

CREATE OR REPLACE FUNCTION update_timestamp()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER set_updated_at
BEFORE UPDATE ON tickets
FOR EACH ROW
EXECUTE FUNCTION update_timestamp();
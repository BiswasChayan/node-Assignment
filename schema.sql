-- Tournament Registration & Leaderboard System — database schema (PostgreSQL)
-- This is a documentation copy of what Sequelize's sync() creates at
-- startup from the models in src/models/. Run this by hand only if you
-- want to provision the schema without relying on sync().

CREATE TABLE players (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  country VARCHAR(255) NOT NULL,
  "createdAt" TIMESTAMP NOT NULL DEFAULT NOW(),
  "updatedAt" TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE tournaments (
  id SERIAL PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  "maxPlayers" INTEGER NOT NULL CHECK ("maxPlayers" > 0),
  "createdAt" TIMESTAMP NOT NULL DEFAULT NOW(),
  "updatedAt" TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE registrations (
  id SERIAL PRIMARY KEY,
  "tournamentId" INTEGER NOT NULL REFERENCES tournaments(id) ON DELETE CASCADE,
  "playerId" INTEGER NOT NULL REFERENCES players(id) ON DELETE CASCADE,
  "createdAt" TIMESTAMP NOT NULL DEFAULT NOW(),
  "updatedAt" TIMESTAMP NOT NULL DEFAULT NOW(),
  UNIQUE ("tournamentId", "playerId")
);

CREATE TABLE scores (
  id SERIAL PRIMARY KEY,
  "tournamentId" INTEGER NOT NULL REFERENCES tournaments(id) ON DELETE CASCADE,
  "playerId" INTEGER NOT NULL REFERENCES players(id) ON DELETE CASCADE,
  score INTEGER NOT NULL CHECK (score >= 0),
  "createdAt" TIMESTAMP NOT NULL DEFAULT NOW(),
  "updatedAt" TIMESTAMP NOT NULL DEFAULT NOW(),
  UNIQUE ("tournamentId", "playerId")
);

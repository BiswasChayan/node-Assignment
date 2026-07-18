# Tournament Registration & Leaderboard System

A full-stack tournament management app built with Node.js, Express, PostgreSQL
(via Sequelize), and a responsive vanilla JavaScript frontend. Create players
and tournaments, register competitors, record scores, and view live standings.

## Features

- Responsive browser dashboard served at `http://localhost:3000`
- Player and tournament creation
- Tournament registration with capacity enforcement
- Score submission and updates
- Ranked leaderboard with correct tie handling
- Consistent JSON API and centralized error handling

## Tech Stack

- Node.js + Express.js
- PostgreSQL
- Sequelize (ORM)
- Vanilla HTML, CSS, and JavaScript frontend
- dotenv, cors

## Project Structure

```
src/
  config/       Sequelize DB connection
  models/       Player, Tournament, Registration, Score + associations
  controllers/  Business logic per resource
  routes/       Route definitions
  middlewares/  404 handler, centralized error handler
  utils/        ApiError, asyncHandler, leaderboard ranking logic (+ self-test)
  app.js        Express app assembly
server.js       Entry point — connects DB, syncs models, starts the server
schema.sql      Hand-written DDL matching the models (reference/documentation)
postman_collection.json   Ready-to-import requests for manual testing
```

## Setup

1. **Install dependencies**
   ```bash
   npm install
   ```

2. **Create a Postgres database**
   ```bash
   createdb tournament_db
   ```

3. **Configure environment variables**
   ```bash
   cp .env.example .env
   # edit .env with your DB credentials
   ```

4. **Run it**
   ```bash
   npm run dev   # nodemon, auto-restart
   # or
   npm start
   ```

   On startup the app connects to Postgres and calls `sequelize.sync()`,
   which creates the four tables automatically if they don't exist yet
   (matching `schema.sql`). No separate migration step is required.

5. **Verify**: `GET http://localhost:3000/health` should return `{"success":true,"message":"OK"}`.

6. **Open the app**: visit `http://localhost:3000` in a browser. The dashboard
   shows IDs in its success messages; use these IDs to register players and
   submit scores.

7. **Try the endpoints**: import `postman_collection.json` into Postman, or use curl (examples below).

## API Reference

All responses are JSON: `{ "success": true, "data": ... }` on success, or
`{ "success": false, "message": "..." }` on error.

### Create Player
`POST /players`
```json
{ "name": "Alice", "email": "alice@example.com", "country": "USA" }
```
- 201 on success
- 400 if a field is missing/invalid
- 409 if the email is already registered

### Create Tournament
`POST /tournaments`
```json
{ "name": "Summer Cup", "maxPlayers": 8 }
```
- 201 on success
- 400 if `maxPlayers` isn't a positive integer

### Register Player
`POST /tournaments/:id/register`
```json
{ "playerId": 1 }
```
- 201 on success
- 404 if the tournament or player doesn't exist
- 409 if already registered, or the tournament is full

### Submit Score
`POST /tournaments/:id/score`
```json
{ "playerId": 1, "score": 42 }
```
- 201 on first submission, 200 on update (resubmitting overwrites the previous score)
- 400 if score < 0 or the player isn't registered for this tournament
- 404 if the tournament or player doesn't exist

### Leaderboard
`GET /tournaments/:id/leaderboard`

Returns all registered players ranked by score, descending. A registered
player who hasn't submitted a score yet appears with `score: 0` (registration
and scoring are separate steps in the spec, so this keeps the leaderboard
complete rather than silently dropping people). Ties share a rank; the next
distinct score resumes at the correct position (e.g. `1, 2, 2, 4`).

### Player Rank
`GET /tournaments/:id/player/:playerId`

Returns that one player's `{ playerId, name, country, score, rank }` within
the tournament. 404 if the player isn't registered for it.

## Error Handling

Every route is wrapped in `asyncHandler`, so any thrown `ApiError(status, message)`
or Sequelize error is caught centrally in `middlewares/errorHandler.js` and
turned into a consistent JSON response — no repeated try/catch in controllers.
Covered cases: missing/invalid fields, not-found player/tournament, full
tournament, duplicate registration, unregistered player submitting a score,
and negative scores.

## Design Notes & Known Limitations

- **Leaderboard defaults unscored players to 0** rather than omitting them —
  arguably either behavior is defensible; this was the more complete option.
- **Registration capacity check** (`count >= maxPlayers`) is a straightforward
  read-then-write. Under heavy concurrent load two requests could both pass
  the check before either inserts, technically over-filling a tournament by a
  few seats. Fixing this properly means wrapping the check + insert in a
  serializable transaction (or a row lock on the tournament) — reasonable
  next step for a production version, but not needed to satisfy the
  functional spec for a single-user test.
- **`sequelize.sync()` instead of migrations**: kept the DB setup to one
  command for a 3-day assignment. `schema.sql` documents the exact same
  shape in case you'd rather run migrations by hand or grade the SQL directly.

## Testing

The leaderboard ranking algorithm (tie handling, sort order) has a standalone
test with no dependencies:
```bash
npm run test:ranking
```
For the rest, use the included Postman collection or curl against a running
server — that needs the full DB stack up, so it's a manual step here rather
than an automated one.

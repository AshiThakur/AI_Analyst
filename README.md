# AI SQL Analyst

A full-stack application for conversational SQL analysis against PostgreSQL databases. The repository is organized as a monorepo with an ASP.NET Core Web API backend, a React + TypeScript frontend, and a PostgreSQL e-commerce demo database configured with read-only analyst permissions.

## Tech Stack

- **Backend**: .NET 10 (`net10.0`), ASP.NET Core Minimal APIs, Entity Framework Core, Npgsql (`Npgsql.EntityFrameworkCore.PostgreSQL`), OpenAPI (`Microsoft.AspNetCore.OpenApi`)
- **Frontend**: React 19, TypeScript, Vite 8, React Compiler (`babel-plugin-react-compiler`), ESLint
- **Database**: PostgreSQL (application metadata via EF Core + `ecommerce_demo` sample analytics database)

## Repository Structure

```text
AI_Analyst/
├── backend/
│   ├── AI-Analyst.slnx
│   └── AI.SqlAnalyst.Api/
│       ├── Domain/
│       │   ├── Entities/          # User, DatabaseConnection, Conversation, Message, QueryExecution
│       │   └── Enums/             # DatabaseProvider, MessageRole, QueryExecutionStatus
│       ├── Infrastructure/
│       │   └── Database/
│       │       ├── Database/      # AppDbContext and EF Core entity configurations
│       │       └── Migrations/    # InitialCreate, AddConversationAndQueryHistory
│       ├── Properties/
│       │   └── launchSettings.json
│       ├── AI.SqlAnalyst.Api.csproj
│       ├── AI.SqlAnalyst.Api.http
│       ├── appsettings.json
│       ├── appsettings.Development.json
│       └── Program.cs
├── database/
│   └── ecommerce_demo/
│       ├── 01_schema.sql          # Tables, constraints, and column/table comments
│       ├── 02_seed_data.sql       # Deterministic sample data generation
│       ├── 03_indexes.sql         # Query performance indexes and ANALYZE
│       └── 04_permissions.sql     # Read-only analyst_reader role and session safeguards
└── frontend/
    ├── src/
    │   ├── App.tsx                # Health-check integration UI
    │   └── main.tsx
    ├── package.json
    └── vite.config.ts
```

## Architecture & Data Model

### Application Database (`AppDbContext`)

Entity Framework Core manages the application state in PostgreSQL using the following tables:

| Table | Entity | Description |
| --- | --- | --- |
| `users` | `User` | Registered users (`Id`, `Name`, unique `Email`, timestamps). |
| `database_connections` | `DatabaseConnection` | Target database connection configs per user (`Provider` defaults to `PostgreSql`, `Host`, `Port`, `DatabaseName`, `Username`, `SecretReference`, `IsActive`). |
| `conversations` | `Conversation` | Analytical chat sessions tied to a `User` and `DatabaseConnection` (`Title`, `IsArchived`, timestamps). |
| `messages` | `Message` | Conversation messages with `Role` (`User`, `Assistant`, `System`, `Tool`) and `Content`. |
| `query_executions` | `QueryExecution` | Tracked SQL runs per message (`GeneratedSql`, `Status`, `AttemptNumber`, `ExecutionTimeMs`, `RowCount`, `ErrorMessage`, timestamps) with check constraints on attempt numbers, execution time, and row count. |

### Demo Analytics Database (`database/ecommerce_demo`)

The `ecommerce_demo` scripts provide a realistic target database for testing read-only SQL generation and execution:

- **Schema (`01_schema.sql`)**: `customers`, `products`, `orders`, `order_items` (including stored generated `line_total`), and `payments`.
- **Seed Data (`02_seed_data.sql`)**: Uses `SETSEED(0.42)` to populate 1,000 customers, 200 products across 5 categories (`Electronics`, `Clothing`, `Home`, `Fitness`, `Accessories`), 10,000 orders, 30,000 order items, and payment records (including simulated failed payment attempts).
- **Indexes (`03_indexes.sql`)**: Creates indexes on `orders`, `order_items`, `products`, and `payments`, then runs `ANALYZE`.
- **Permissions (`04_permissions.sql`)**: Provisions a hardened `analyst_reader` login role:
  - `NOSUPERUSER`, `NOCREATEDB`, `NOCREATEROLE`, `NOREPLICATION`, `NOBYPASSRLS`, `CONNECTION LIMIT 5`
  - Revokes `PUBLIC` database `CONNECT`/`TEMPORARY` and schema `CREATE` privileges
  - Grants `SELECT`-only access on the five `public` tables
  - Enforces `default_transaction_read_only = ON`, `statement_timeout = '10s'`, `lock_timeout = '2s'`, `idle_in_transaction_session_timeout = '30s'`, and `search_path = pg_catalog, public`

## Prerequisites

- [.NET 10 SDK](https://dotnet.microsoft.com/)
- [Node.js](https://nodejs.org/) (with `npm`)
- [PostgreSQL](https://www.postgresql.org/)

## Getting Started

### 1. Configure and Run the Backend API

From `backend/AI.SqlAnalyst.Api`, configure the PostgreSQL connection string (`ConnectionStrings:DefaultConnection`) using .NET User Secrets or `appsettings.Development.json`:

```powershell
cd backend/AI.SqlAnalyst.Api
dotnet user-secrets set "ConnectionStrings:DefaultConnection" "Host=localhost;Port=5432;Database=ai_analyst;Username=postgres;Password=your_password"
```

Apply EF Core migrations and start the API:

```powershell
dotnet ef database update
dotnet run
```

By default (`launchSettings.json`):
- `http` profile: `http://localhost:5207`
- `https` profile (`dotnet run --launch-profile https`): `https://localhost:7007` and `http://localhost:5207`
- In Development, OpenAPI metadata is mapped via `app.MapOpenApi()`.
- CORS (`FrontendPolicy`) allows requests from `http://localhost:5173`.

### 2. Set Up the Demo PostgreSQL Database

Create the `ecommerce_demo` database and execute the SQL scripts in order:

```powershell
psql -U postgres -c "CREATE DATABASE ecommerce_demo;"
psql -U postgres -d ecommerce_demo -f database/ecommerce_demo/01_schema.sql
psql -U postgres -d ecommerce_demo -f database/ecommerce_demo/02_seed_data.sql
psql -U postgres -d ecommerce_demo -f database/ecommerce_demo/03_indexes.sql
psql -U postgres -d ecommerce_demo -f database/ecommerce_demo/04_permissions.sql
```

*(Optional)* Set a password for `analyst_reader` if connecting over TCP/password auth:

```sql
ALTER ROLE analyst_reader WITH PASSWORD 'your_readonly_password';
```

### 3. Run the Frontend

```powershell
cd frontend
npm install
npm run dev
```

The Vite dev server starts at `http://localhost:5173` and checks backend status against `http://localhost:5207/api/health`.

Available frontend scripts (`frontend/package.json`):
- `npm run dev` — Start Vite development server
- `npm run build` — Type-check with `tsc -b` and build for production
- `npm run lint` — Run ESLint
- `npm run preview` — Preview the production build

## Current API Endpoints

Defined in `backend/AI.SqlAnalyst.Api/Program.cs` (and testable via `backend/AI.SqlAnalyst.Api/AI.SqlAnalyst.Api.http`):

| Method | Route | Description |
| --- | --- | --- |
| `GET` | `/api/health` | Returns service health status and UTC ISO-8601 timestamp. |
| `GET` | `/api/db-test:` | Tests PostgreSQL connectivity using `AppDbContext.Database.CanConnectAsync()`. |

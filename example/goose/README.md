# Goose Backend with a Svelte Frontend

This example runs a Goose API on port `18081` and a Svelte/Vite development
server on port `5173`. Vite proxies `/api` requests to Goose, so browser
requests stay same-origin during development.

## Requirements

- Goose v2026.5 and a working C toolchain
- Node.js and npm

## Run the Goose API

From the repository root in PowerShell:

```powershell
goose fetch example/goose/server.goose
goose check example/goose/server.goose
goose build -o target/debug/goose_example.exe example/goose/server.goose
.\target\debug\goose_example.exe
```

Keep the API running in this terminal.

## Run the Svelte frontend

In a second PowerShell terminal:

```powershell
Set-Location example\goose\frontend
npm.cmd ci
npm.cmd run dev
```

Open the local URL printed by Vite. The page checks `/api/health` and lets you
submit a name to `/api/greeting/:name`.

## Build the frontend

```powershell
Set-Location example\goose\frontend
npm.cmd ci
npm.cmd run build
```

Vite writes production assets to `target\debug\goose-example-frontend`. Host
those assets with a static web server or reverse proxy `/api` to the Goose
process. This example does not add static-file serving to the framework.

# FA Cup Finals API

[![Flake-8](https://github.com/costa365/fa-cup-finals/actions/workflows/flake8-lint.yml/badge.svg)](https://github.com/marketplace/actions/flake8-action)

A FastAPI-based REST API serving historical data about FA Cup Finals from 1872 to present.

## Features

- Get detailed information about any FA Cup final
- Historical data including winners, scores, venues, and attendance
- Docker containerized application

## API Endpoints

### Get Final by Year

```
GET /final/{year}
```

Example response:
```json
{
  "year": "1989–1990",
  "winner": "Manchester United (7)",
  "runner_up": "Crystal Palace",
  "score": "3–3",
  "notes": "AET.",
  "venue": "Wembley Stadium (original)",
  "attendance": "80,000",
  "replay_score": "1–0",
  "replay_venue": "Wembley Stadium (original)",
  "replay_attendance": "80,000"
}
```

## Setup

### Using Docker

1. Build and start the container:
```bash
docker-compose up -d
```

2. The API will be available at http://localhost:8000

### Local Development

1. Install dependencies:
```bash
pip install -r requirements.txt
```

2. Run the application:
```bash
uvicorn main:app --reload
```

### Bash Script
Use fa-cup.sh to retrieve FA Cup final data for a specific year and display it neatly formatted in the terminal.
```bash
$ ./fa-cup.sh 1990
┌──────────────────────────────────────────┐
│               FA Cup Final               │
│                                          │
│ Year: 1989–1990                          │
│ Winner: Manchester United (7)            │
│ Runner-up: Crystal Palace                │
│ Score: 3–3                               │
│ Notes: AET.                              │
│ Venue: Wembley Stadium (original)        │
│ Attendance: 80,000                       │
│ Replay score: 1–0                        │
│ Replay venue: Wembley Stadium (original) │
│ Replay attendance: 80,000                │
└──────────────────────────────────────────┘
```

## Documentation

API documentation is available at:
- Swagger UI: http://localhost:8000/docs
- ReDoc: http://localhost:8000/redoc

## Data Source

The data is sourced from [Wikipedia](https://en.wikipedia.org/wiki/List_of_FA_Cup_finals):
- Match results
- Venues
- Attendance figures
- Replay information
- Special notes and historical context



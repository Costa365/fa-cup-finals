from pydantic import BaseModel


class Final(BaseModel):
    year: str
    winner: str
    runner_up: str
    score: str
    notes: str
    venue: str
    attendance: str
    replay_score: str
    replay_venue: str
    replay_attendance: str

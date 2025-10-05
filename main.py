from fastapi import FastAPI, HTTPException
from models import Final
import csv
import re

app = FastAPI()
finals = {}


def load_data():
    with open("fa-cup.csv", newline="") as csvfile:
        reader = csv.reader(csvfile)
        next(reader)
        for row in reader:
            notes = ''
            winner = row[1]
            score = row[2]
            if '*' in score:
                notes += "AET. "
            if '*' in row[6]:
                notes += "Reply - AET. "
            if '†' in score:
                notes += "Penalties AET. "
            if '‡' in winner:
                notes += "Double (League title). "
            if '§' in winner:
                notes += "Treble (League title & League Cup). "
            if '#' in winner:
                notes += "Treble (League title, FA Cup and Champions League). "
            finals[row[0].split('–')[1]] = Final(
                year=row[0],
                winner=re.sub(
                    r'\s+', ' ',
                    re.sub(r"[*,†,‡,§,#]", "", winner)
                ).strip(),
                runner_up=row[3],
                score=re.sub(r"[*,†,‡,§,#]", "", score).strip(),
                notes=notes.strip(),
                venue=row[4],
                attendance=row[5],
                replay_score=row[6].replace(' (R)', '').replace(' *', ''),
                replay_venue=row[7],
                replay_attendance=row[8]
            )


@app.on_event("startup")
async def startup_event():
    load_data()


@app.get("/final/{year}", response_model=Final)
def get_final(year: str):
    if year not in finals:
        raise HTTPException(status_code=400, detail="Final not found")
    return finals[year]

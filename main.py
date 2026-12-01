from typing import Optional
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
import joblib
import pandas as pd
from pydantic import BaseModel

app = FastAPI(title="Match Predictor")

app.add_middleware(
    CORSMiddleware,  # type: ignore
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

ARTIFACTS = joblib.load("best_model.pkl")
DEFAULT_LEAGUE = "Premier League"


class MatchRequest(BaseModel):
    league: Optional[str] = DEFAULT_LEAGUE
    home_team: str
    away_team: str


def get_model_prediction(league: str, home_team: str, away_team: str):
    league_data = ARTIFACTS[league]
    model = league_data["model"]
    model_columns = league_data["columns"]

    input_df = pd.DataFrame([{"HomeTeam": home_team, "AwayTeam": away_team}])
    input_encoded = pd.get_dummies(input_df).reindex(
        columns=model_columns, fill_value=0
    )

    probs = model.predict_proba(input_encoded)[0].tolist()
    probs = [round(p, 2) for p in probs]

    outcomes = ["Home Win", "Draw", "Away Win"]
    best_index = probs.index(max(probs))

    return outcomes[best_index], probs


@app.get("/")
def health_check():
    return {"status": "running", "leagues": list(ARTIFACTS.keys())}


@app.get("/leagues")
def get_leagues():
    return {"leagues": list(ARTIFACTS.keys())}


@app.get("/teams")
def get_teams(league: str = DEFAULT_LEAGUE):
    if league not in ARTIFACTS:
        raise HTTPException(
            status_code=404, detail=f"League '{league}' not found"
        )
    return {"league": league, "teams": ARTIFACTS[league]["teams"]}


@app.post("/predict")
def predict_match(request: MatchRequest):
    league = request.league or DEFAULT_LEAGUE
    if league not in ARTIFACTS:
        raise HTTPException(
            status_code=404, detail=f"League '{league}' not found"
        )

    available_teams = ARTIFACTS[league]["teams"]

    if request.home_team == request.away_team:
        raise HTTPException(
            status_code=400, detail="Home and away teams must be different"
        )
    if (
        request.home_team not in available_teams
        or request.away_team not in available_teams
    ):
        raise HTTPException(
            status_code=404, detail="Team not found in this league"
        )

    outcome, probs = get_model_prediction(
        league, request.home_team, request.away_team
    )
    return {
        "home_team": request.home_team,
        "away_team": request.away_team,
        "prediction": outcome,
        "probabilities": {
            "home_win": probs[0],
            "draw": probs[1],
            "away_win": probs[2],
        },
    }


if __name__ == "__main__":
    import uvicorn

    uvicorn.run("main:app", host="127.0.0.1", port=8000, reload=True)
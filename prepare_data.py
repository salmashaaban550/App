from pathlib import Path
import numpy as np
import pandas as pd

RAW_DIR = Path("data/raw")
CLEAN_DIR = Path("data/clean")
CLEAN_DIR.mkdir(parents=True, exist_ok=True)

TARGET_COLS = ["Season", "HomeTeam", "AwayTeam", "FullTimeResult"]


def prepare_premier_league():
    df = pd.read_csv(RAW_DIR / "PremierLeague.csv")
    df.columns = df.columns.str.strip()
    if "FTR" in df.columns:
        df = df.rename(columns={"FTR": "FullTimeResult"})
    df = df[TARGET_COLS].dropna()
    df.to_csv(CLEAN_DIR / "PremierLeague_clean.csv", index=False)
    print(f"✅ PremierLeague_clean.csv saved ({len(df)} rows)")


def prepare_la_liga():
    df = pd.read_csv(RAW_DIR / "LaLiga.csv")
    df.columns = df.columns.str.strip()
    if "FTR" in df.columns:
        df = df.rename(columns={"FTR": "FullTimeResult"})
    df = df[df["Season"] != "2025-26"]
    df = df[TARGET_COLS].dropna()
    df.to_csv(CLEAN_DIR / "LaLiga_clean.csv", index=False)
    print(f"✅ LaLiga_clean.csv saved ({len(df)} rows)")


def prepare_bundesliga():
    df = pd.read_csv(RAW_DIR / "BLeague.csv", encoding="utf-8")
    df.columns = df.columns.str.strip()
    df = df.rename(columns={
        "SEASON": "Season",
        "HOME_TEAM": "HomeTeam",
        "AWAY_TEAM": "AwayTeam",
    })
    df["FullTimeResult"] = np.select(
        [df["WIN_HOME"] == 1, df["DRAW"] == 1, df["WIN_AWAY"] == 1],
        ["H", "D", "A"],
        default="D",
    )
    df = df[TARGET_COLS].dropna()
    df.to_csv(CLEAN_DIR / "Bundesliga_clean.csv", index=False)
    print(f"✅ Bundesliga_clean.csv saved ({len(df)} rows)")


def prepare_serie_a():
    df = pd.read_csv(RAW_DIR / "serieA.csv")
    df.columns = df.columns.str.strip()
    cols_lower = {c.lower(): c for c in df.columns}

    # Keep home matches only so each match is recorded once.
    df = df[df[cols_lower["venue"]] == "Home"].copy()

    # Exclude the current incomplete season (2025).
    season_num = pd.to_numeric(df[cols_lower["season"]], errors="coerce")
    df = df[season_num != 2025].copy()
    season_num = season_num[season_num != 2025].astype(int)

    # Normalize seasons to formats such as 2023-24 and 2024-25.
    df["Season"] = (
        season_num.astype(str) + "-" + (season_num + 1).astype(str).str[-2:]
    )

    df = df.rename(
        columns={
            cols_lower["team"]: "HomeTeam",
            cols_lower["opponent"]: "AwayTeam",
        }
    )
    df["FullTimeResult"] = df[cols_lower["result"]].map(
        {"W": "H", "D": "D", "L": "A"}
    )
    df = df[TARGET_COLS].dropna()
    df.to_csv(CLEAN_DIR / "SerieA_clean.csv", index=False)
    print(f"✅ SerieA_clean.csv saved ({len(df)} rows)")


if __name__ == "__main__":
    prepare_premier_league()
    prepare_la_liga()
    prepare_bundesliga()
    prepare_serie_a()
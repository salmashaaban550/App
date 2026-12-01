import joblib
import pandas as pd
from sklearn.metrics import accuracy_score
from sklearn.model_selection import train_test_split
from sklearn.neural_network import MLPClassifier

LEAGUES_FILES = {
    "Premier League": "data/clean/PremierLeague_clean.csv",
    "La Liga": "data/clean/LaLiga_clean.csv",
    "Bundesliga": "data/clean/Bundesliga_clean.csv",
    "Serie A": "data/clean/SerieA_clean.csv",
}

artifacts = {}

for league_name, file_path in LEAGUES_FILES.items():
    print(f"\n================ {league_name} ================")
    df = pd.read_csv(file_path)

    # Select the last 5 complete seasons (300+ matches covers Germany's 306 and other leagues' 380).
    season_counts = df["Season"].value_counts()
    complete_seasons = season_counts[season_counts >= 300].index
    recent_seasons = sorted(complete_seasons)[-5:]

    df_recent = df[df["Season"].isin(recent_seasons)].copy()
    latest_season = recent_seasons[-1]
    current_teams = sorted(
        df_recent[df_recent["Season"] == latest_season]["HomeTeam"]
        .unique()
        .tolist()
    )
    print(f"Seasons: {recent_seasons} | Teams ({len(current_teams)}): {current_teams[:3]}...")

    result_mapping = {"H": 0, "D": 1, "A": 2}
    y = df_recent["FullTimeResult"].map(result_mapping)
    X = pd.get_dummies(df_recent[["HomeTeam", "AwayTeam"]])

    X_train, X_test, y_train, y_test = train_test_split(
        X, y, test_size=0.2, random_state=42, stratify=y
    )

    models = {
        "Shallow NN (1 Hidden Layer - 32)": MLPClassifier(
            hidden_layer_sizes=(32,),
            activation="relu",
            solver="adam",
            alpha=0.01,
            max_iter=500,
            early_stopping=True,
            random_state=42,
        ),
        "Deep NN - ReLU (2 Hidden Layers - 64, 32)": MLPClassifier(
            hidden_layer_sizes=(64, 32),
            activation="relu",
            solver="adam",
            alpha=0.01,
            max_iter=500,
            early_stopping=True,
            random_state=42,
        ),
        "Deep NN - Tanh (3 Hidden Layers - 128, 64, 32)": MLPClassifier(
            hidden_layer_sizes=(128, 64, 32),
            activation="tanh",
            solver="adam",
            alpha=0.01,
            max_iter=500,
            early_stopping=True,
            random_state=42,
        ),
    }

    best_model = None
    best_name = ""
    best_acc = 0.0

    for name, model in models.items():
        model.fit(X_train, y_train)
        acc = accuracy_score(y_test, model.predict(X_test))
        print(f"{name}: {acc:.4f}")

        if acc > best_acc:
            best_acc = acc
            best_name = name
            best_model = model

    print(f"✅ Winner for {league_name}: {best_name} ({best_acc:.4f})")

    artifacts[league_name] = {
        "model": best_model,
        "model_name": best_name,
        "columns": X.columns.tolist(),
        "teams": current_teams,
    }

joblib.dump(artifacts, "best_model.pkl")
print("\n🎉 All 4 leagues saved to best_model.pkl!")
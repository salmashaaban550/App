# ⚽ Football Match Outcome Predictor

A Multi-Class Classification application that predicts football match results (**Home Win**, **Draw**, or **Away Win**) across 4 European leagues (**Premier League**, **La Liga**, **Bundesliga**, and **Serie A**) using `MLPClassifier` neural networks.

☁️ **Deployment:** Deployed and hosted on **Microsoft Azure**.

## 🔄 How It Works
1. **Input:** Select a league, choose the **HOME** and **AWAY** teams, and click **Predict**.
2. **Processing:** Teams are One-Hot Encoded and passed to the league's best-performing neural network saved in `best_model.pkl`.
3. **Output:** Displays the predicted outcome (`HOME Win`, `DRAW`, `AWAY Win`) along with probability percentages for each result.

## 🧠 Models Evaluated
Trained on the last 5 complete seasons per league (80/20 stratified split). The script automatically selects and saves the highest-accuracy architecture for each league:
* **Shallow NN:** 1 hidden layer `(32,)`, `relu`
* **Deep NN (ReLU):** 2 hidden layers `(64, 32)`, `relu`
* **Deep NN (Tanh):** 3 hidden layers `(128, 64, 32)`, `tanh`

# 1. Install dependencies
pip install numpy pandas scikit-learn joblib

# 2. Clean raw datasets
python prepare_data.py

# 3. Train models and export best_model.pkl
python train_models.py
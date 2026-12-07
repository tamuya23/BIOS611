# Source data

This project uses the training portion of the Kaggle **Mechanisms of Action
(MoA) Prediction** competition:

https://www.kaggle.com/competitions/lish-moa/data

Required files, kept in this directory:

- `train_features.csv`
- `train_drug.csv`
- `train_targets_scored.csv`

The original CSVs are excluded from Git and from the submission archive. The
data remain subject to the competition's terms; the code does not grant a new
license to redistribute them.

`make data` retrieves original-format files from a public third-party research
mirror, pinned to commit `dd5df1650c25c88617759cf07506372f7f9a0a64`:

https://github.com/pablormier/kaggle-lish-moa-annotated/tree/dd5df1650c25c88617759cf07506372f7f9a0a64/dataset/kaggle

This mirror is not the official competition distributor. Alternatively, obtain
the three CSVs from Kaggle and put them here. Exact SHA-256 fingerprints of the
analyzed files and source URLs are recorded in `provenance/data_manifest.json`.
`python3 scripts/download_data.py --verify` checks existing files without
network access. The script stops rather than overwriting a mismatched file.

Only the training files are analyzed. The competition test set and optional
nonscored labels are not needed for this exploratory course project.


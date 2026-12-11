# Results on real data

This page shows the results of `achetrail-eval` on WESAD and SWELL-KW. The model is a random forest with 200 trees and seed 0. The score is balanced accuracy. A score of 0.5 is chance level.

## Command

```sh
cd eval
uv run achetrail-eval --wesad /path/to/WESAD --swell "/path/to/D - Physiology features (HR_HRV_SCL - final).csv"
```

## Table

| Dataset | Features | Split | Balanced accuracy | F1 | Folds | Subject overlap |
|---|---|---|---|---|---|---|
| WESAD | heart | random | 0.844 | 0.765 | 5 | yes |
| WESAD | heart | loso | 0.831 | 0.755 | 15 | no |
| WESAD | watch | random | 0.846 | 0.770 | 5 | yes |
| WESAD | watch | loso | 0.836 | 0.760 | 15 | no |
| WESAD | full | random | 0.967 | 0.952 | 5 | yes |
| WESAD | full | loso | 0.876 | 0.803 | 15 | no |
| SWELL | heart | random | 0.546 | 0.573 | 5 | yes |
| SWELL | heart | loso | 0.452 | 0.396 | 23 | no |
| WESAD -> SWELL | heart | cross-dataset | 0.501 | 0.005 | 1 | no |
| SWELL -> WESAD | heart | cross-dataset | 0.647 | 0.540 | 1 | no |

## Data

- WESAD: 15 subjects. Wrist sensor. One row for each 60-second window. Stress is the TSST period. Baseline and amusement are not stress.
- SWELL-KW: file "D - Physiology features (HR_HRV_SCL - final).csv". 25 subjects. 23 subjects have heart data. One row for each minute. Time pressure (T) and interruption (I) are stress. Relax (R) and neutral (N) are not stress. The value 999 is missing data. About half of the heart rows are missing.
- SWELL does not have SDNN. Thus SWELL and the cross-dataset tests use the "heart" feature set (heart rate and RMSSD).

## Findings

1. On WESAD with all wrist features, balanced accuracy decreases from 0.967 (random split) to 0.876 (leave-one-subject-out). The random split puts data from one subject in train and test.
2. On WESAD with heart features only, the decrease is small (0.844 to 0.831). The heart rate change in the TSST is large and the same in most subjects.
3. On SWELL, heart features do not detect stress. Leave-one-subject-out gives 0.452, which is below chance level.
4. When the test set is a different dataset, the result is near chance level. WESAD to SWELL gives 0.501. The model labels almost all SWELL minutes as not stress (F1 0.005). SWELL to WESAD gives 0.647.
5. Thus a high score in one laboratory protocol does not show that a watch detects stress in office work or in daily life.

## Limits

- SWELL stress is a mild office task. WESAD stress is a public speech and arithmetic test. The stress level is different.
- WESAD heart rate and RMSSD come from peaks in the wrist BVP signal. SWELL values come from ECG. The quality is different.
- These results use one seed. A different seed can change a score by a small quantity. Do not use the third digit to compare two results.

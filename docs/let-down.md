# Let-down detection on WESAD

This page answers one question: can wrist data show stress let-down? The answer from WESAD is: only in part. A model can see that a person is no longer in the stress task. It cannot reliably tell let-down from ordinary calm.

## Command

```sh
cd eval
uv run achetrail-eval --wesad /path/to/WESAD --let-down
```

## Is WESAD sufficient?

WESAD is sufficient for a first test in a laboratory. It is not sufficient to show that let-down detection operates in daily life.

- All 15 subjects have a rest of 15 to 24 minutes after the stress task (TSST). A guided meditation of 6 to 7 minutes follows.
- WESAD gives the meditation a label. It does not give the rest a label. Thus we make the rest label from the time of the protocol.
- After each condition, the subject gives a score for "Stressed". The score decreased from the stress task to the subsequent meditation in 14 of 15 subjects. In S4 it did not change. There is no score at the end of the rest.
- Each subject also has a rest and a meditation after a funny video (amusement). These periods do not follow the stress task directly. They are the control.

## Labels

| Label | Definition |
|---|---|
| Rest after stress | From the end of the TSST to the start of the next meditation. Includes questionnaires and a short reading task. |
| Meditation after stress | The first meditation after the TSST. |
| Rest after amusement (control) | From the end of the amusement to the start of the next meditation. |
| Meditation after amusement (control) | The first meditation after the amusement. |

## Method

- One row is one 60-second window. The model is a random forest with 200 trees and seed 0.
- Each test uses leave-one-subject-out. No subject is in train and test.
- "watch" is heart rate, SDNN, and RMSSD. "full" adds skin conductance and skin temperature.
- "personal baseline" subtracts the mean of the baseline period of the same subject. This needs approximately 20 minutes of calm data from each new user.
- The 95% interval is a bootstrap across subjects. Balanced accuracy of 0.5 is chance level.
- The event test trains a stress model on the other subjects and runs it on the full recording. A let-down event is 3 minutes or more of stress and then 2 minutes of no stress, after a 3-minute median filter. A hit is an event 0 to 10 minutes after the end of the TSST. All other events are false alarms. We set these values before the first run and did not adjust them.
- "Expected by chance" is the number of hits if the same number of events occur at random times.

## Results

| Comparison | Features | Scale | Balanced accuracy | 95% interval | Subjects |
|---|---|---|---|---|---|
| rest after stress vs stress | watch | raw | 0.645 | 0.579 to 0.715 | 15 |
| meditation after stress vs stress | watch | raw | 0.886 | 0.788 to 0.966 | 15 |
| rest after stress vs rest after amusement | watch | raw | 0.525 | 0.466 to 0.587 | 15 |
| meditation after stress vs meditation after amusement | watch | raw | 0.597 | 0.530 to 0.670 | 15 |
| rest after stress vs stress | full | raw | 0.660 | 0.593 to 0.729 | 15 |
| meditation after stress vs stress | full | raw | 0.882 | 0.792 to 0.960 | 15 |
| rest after stress vs rest after amusement | full | raw | 0.567 | 0.490 to 0.644 | 15 |
| meditation after stress vs meditation after amusement | full | raw | 0.606 | 0.527 to 0.694 | 15 |
| rest after stress vs stress | watch | personal baseline | 0.607 | 0.553 to 0.667 | 15 |
| meditation after stress vs stress | watch | personal baseline | 0.803 | 0.726 to 0.874 | 15 |
| rest after stress vs rest after amusement | watch | personal baseline | 0.501 | 0.455 to 0.547 | 15 |
| meditation after stress vs meditation after amusement | watch | personal baseline | 0.516 | 0.429 to 0.603 | 15 |
| rest after stress vs stress | full | personal baseline | 0.779 | 0.697 to 0.856 | 15 |
| meditation after stress vs stress | full | personal baseline | 0.904 | 0.832 to 0.958 | 15 |
| rest after stress vs rest after amusement | full | personal baseline | 0.586 | 0.496 to 0.680 | 15 |
| meditation after stress vs meditation after amusement | full | personal baseline | 0.683 | 0.578 to 0.783 | 15 |

| Features | Scale | Let-down detected | Expected by chance | False alarms | False alarms per hour |
|---|---|---|---|---|---|
| watch | raw | 11 of 15 | 3.5 | 24 | 1.07 |
| full | raw | 7 of 15 | 3.1 | 24 | 1.07 |
| watch | personal baseline | 5 of 15 | 3.0 | 25 | 1.11 |
| full | personal baseline | 7 of 15 | 2.9 | 23 | 1.02 |

Self-reported stress decreased after the stress period in 14 of 15 subjects.

## Findings

1. The meditation after stress is easy to tell from the stress task (0.80 to 0.90). This shows a change of state. It does not show let-down, because all calm periods are different from the stress task.
2. The rest after stress is hard to tell from the rest after amusement. All four results are 0.50 to 0.59, and all four intervals include 0.5.
3. With watch features, the meditation after stress is near the control. The raw result is 0.597 and its interval (0.530 to 0.670) is above chance. With a personal baseline the result is 0.516, thus the raw result is not reliable.
4. The best result against a control is 0.683 (full features, personal baseline). It comes from skin temperature. Without temperature the result is 0.579 (interval 0.481 to 0.678). With temperature only it is 0.672. Two subjects felt cold in the room of the stress task. Thus the room can be the cause.
5. The best event test finds the end of stress in 11 of 15 subjects. Chance gives 3.5. It also gives 24 false alarms, which is approximately 1 each hour. Thus 11 of 35 alarms are correct.
6. With seeds 1, 2, and 3, the best event test finds 11 or 12 of 15 subjects and gives 23 to 25 false alarms. The conclusions do not change.

## What this means for the app

- Heart data can show the end of a strong stress period, if the app first detects the stress.
- One false alarm each hour is too many for a let-down alert.
- Do not tell users that the watch detects let-down. Ask the user to confirm a possible let-down in the diary.

## Limits

- There are 15 subjects and one strong laboratory stressor for each subject. Let-down in the evidence for migraine occurs across hours or days. This test covers minutes.
- The order of rest and time are not fully controlled. The rest after stress is longer (15 to 24 minutes) than the rest after amusement (4 to 10 minutes).
- In eight subjects the stress task comes after the amusement. In seven subjects it comes before. For these seven subjects, the control period is also after stress, but later.
- There are 16 comparisons and no correction for multiple tests.
- The sensor is an Empatica E4 on a still person. An Apple Watch gives fewer heart rate variability values. Movement decreases the quality.
- Balanced accuracy uses one seed. Do not use the third digit to compare two results.

## Next data

- The "Wearable Device Dataset from Induced Stress and Structured Exercise Sessions" has 36 subjects with an E4, rest periods between stress tasks, and a stress score before and after each task and rest. It also has exercise, which can test false alarms. We did not test it. Source: https://physionet.org/content/wearable-device-dataset/1.0.1/
- The diary and watch data of AcheTrail users, with consent, is the only source that can test let-down in daily life.

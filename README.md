# Interval Summaries of Fuzzy Sets

This repository contains the code and user study materials for the paper "Making Sense of Uncertain and Vague Information Through Interval Summaries," accepted for publication in *IEEE Transactions on Fuzzy Systems*.

## Citation

If you use the code or materials in this repository, please cite:

> Y. Zhao, C. Wagner, V. Kreinovich, B. Ryan, and D. Pekaslan, "Making Sense of Uncertain and Vague Information Through Interval Summaries," *IEEE Transactions on Fuzzy Systems*, accepted for publication, Dec. 2026.

```bibtex
@article{zhao2026interval,
  author  = {Yu Zhao and Christian Wagner and Vladik Kreinovich and Brendan Ryan and Direnc Pekaslan},
  title   = {Making Sense of Uncertain and Vague Information Through Interval Summaries},
  journal = {IEEE Transactions on Fuzzy Systems},
  year    = {2026},
  note    = {Accepted for publication}
}
```

## Contents

| Path | Description |
|---|---|
| `R/ivd.R` | The interval-valued defuzzification methods: IALC, NUW, DUW, and DU |
| `synthetic_evaluation.R` | The synthetic data evaluation: Set-1 to Set-8 and the four desirable properties |
| `extended_synthetic_evaluation.R` | The extended synthetic data evaluation: asymmetric peaks, additive noise, and plateaus |
| `real_world_example.R` | The real-world example: rail passenger satisfaction with 14 service aspects |
| `data/rail_satisfaction_intervals.csv` | The interval-valued ratings used in the real-world example, from [ISurvey](https://github.com/Carina-YuZhao/ISurvey) |
| `results/` | Output of `synthetic_evaluation.R`: the intervals and the property evaluation |
| `user_study/Questionnaire.pdf` | The user study questionnaire |

## Running the code

The code needs R with the packages `ggplot2` and `gridExtra`.

```r
install.packages(c("ggplot2", "gridExtra"))
```

Run the scripts from the repository folder:

```
Rscript synthetic_evaluation.R
Rscript extended_synthetic_evaluation.R
Rscript real_world_example.R
```

| Script | Figures | Output folder |
|---|---|---|
| `synthetic_evaluation.R` | Main synthetic data evaluation | `results/` |
| `extended_synthetic_evaluation.R` | Paper Figs. 10-12, supplementary Figs. 7-9 | `results/extended_synthetic/` |
| `real_world_example.R` | Paper Fig. 13, supplementary Fig. 10 | `results/real_world/` |

Each script writes the figures as PNG files and the intervals as `IVD_values.csv`.

## Using a method

```r
source("R/ivd.R")

x <- seq(0, 10, by = 0.01)
y <- approx(c(0, 2, 4, 5, 6, 8, 10), c(0, 0, 1, 0.5, 1, 0, 0), xout = x)$y

IVD(x, y, alpha_levels = seq(0, 1, by = 0.01), method = "DU")
```

`method` can be `"IALC"`, `"NUW"`, `"DUW"`, or `"DU"`.

The methods are also part of the [ISurvey](https://github.com/Carina-YuZhao/ISurvey) toolkit.

## Licence

As for ISurvey, this repository is made available under the [PolyForm Noncommercial License 1.0.0](https://polyformproject.org/licenses/noncommercial/1.0.0).

## Contact

Yu Zhao, yu.zhao2@nottingham.ac.uk

## Acknowledgement

This work was supported by the Engineering and Physical Sciences Research Council [grant number EP/S023305/1] and by the Rail Safety and Standards Board [project ref. COF-MLD-05].

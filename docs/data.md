# Data and timing

The [authors’ public replication archive](https://www.dropbox.com/sh/mmvsr5180zkxrnn/AADLShYnHdxz0Y79v6O1naWta?dl=1) contains the four inputs and the original scripts. The new project needs only the inputs. The Git repository contains no raw observations.

## Get the files

From the repository root in MATLAB, run the following command once.

```matlab
employment.fetchData()
```

The downloader reads only four named ZIP entries. It checks their byte counts and SHA-256 digests before copying them into `data/`. Repeating the command verifies the local files. A partial set or changed file raises an error and leaves existing files alone. The reference digests are recorded in [fetchData.m](../+employment/fetchData.m).

For an offline machine, transfer the downloaded ZIP and use a local path.

```matlab
employment.fetchData("data", "replication.zip")
```

If you already extracted the archive, point the estimator directly to the directory holding all four files.

```matlab
r = run_study(DataFolder=fullfile("replication","Data"), ...
    Models="CSR-Google", Horizons=1, MaxOrigins=4);
```

`employment.readData` checks the schema, dates and numerical values. It accepts a manually supplied folder without checking its hashes. Use `employment.fetchData(folder)` on a complete folder to verify that it is the original release.

## What each file contains

| File | Rows of data | Contents |
| --- | ---: | --- |
| `Employment_growth.xlsx` | 182 | Seasonally adjusted US employment growth from January 2004 through February 2019. |
| `Google_trends.csv` | 181 | Monthly search intensity for 172 terms through January 2019. The single-term benchmark uses `jobs` by name. |
| `MacroandSurvey.xlsx` | 181 | The `current` sheet contains 135 macroeconomic, financial and survey indicators. |
| `Alternative_target_variables.xlsx` | 182 | The `Emp_rel` sheet contains unemployment, payroll and industry series. The other sheet is unused. |

The date column in the search CSV uses `dd-MM-yyyy`. The macro workbook stores month numbers as days of January. For example, February 2004 appears as 2 January 2004. The loader recognizes this pattern only if **every date** matches the expected sequence. It also accepts conventional first-of-month dates. It never sorts, interpolates, shifts or fills gaps.

The final month contains an outcome only. January 2019 is the last one-month forecast origin. February 2019 is its verification month.

## Which outcome should I use?

| `Target` | Meaning | Outcome at horizon h |
| --- | --- | --- |
| `Employment_growth` | Main national series, used for Table 1 | Average of the next h monthly growth observations |
| `UNRATE` | Unemployment rate | Rate in month t + h |
| `DUNRATE` | Change in the log unemployment rate, scaled by 100 in the workbook | Average of the next h observations |
| `PAYEMS` | Nonfarm payroll employment growth | Average of the next h observations |
| `USGOOD`, `CES1021000001`, `USCONS` | Goods-producing industries, mining, construction | Average of the next h observations |
| `MANEMP`, `DMANEMP`, `NDMANEMP` | Manufacturing, durable goods, nondurable goods | Average of the next h observations |
| `SRVPRD`, `USTPU` | Service-providing industries, trade, transportation and utilities | Average of the next h observations |
| `USWTRADE`, `USTRADE` | Wholesale and retail trade | Average of the next h observations |
| `USFIRE`, `USGOVT` | Financial activities and government | Average of the next h observations |

`PAYEMS` and `Employment_growth` are distinct series. The estimator preserves the units in each workbook. Compare normalized scores across targets with care. Absolute errors inherit each series’ units.

## A three-month forecast in March 2008

Take March 2008 as the forecast origin. The model sees search observations through that month. It predicts the average of April, May and June 2008 growth.

- The first training example pairs January 2004 predictors with mean growth in February–April 2004.
- The 48th pairs December 2007 predictors with mean growth in January–March 2008.
- January and February 2008 are too recent to be training origins. Their three-month outcomes are incomplete.
- The rolling benchmark averages those same 48 completed responses.

The project follows the article’s monthly timing convention and uses the released data vintage. It does not reconstruct historical release dates, revisions or the timing of each Google Trends download. A forecast-origin cutoff alone cannot recover that information.

[Return to the study](../README.md)

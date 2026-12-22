# Questions about the source

Phil's prose is not edited. Where the code and the text disagree, or his code
does not run as printed, it is recorded here for a decision.

## Classification: code and text disagree

1. **Nearest neighbor error rate (decided).** The text says 5-fold `vknn` has "the
   same misclassification rate as" `knn.cv` (0.0281). The folds are random and the
   source gives no seed, so most seeds contradict this. The hidden seed, 154, was
   chosen to fit: it reproduces Phil's printed `vlda` and `vknn` tables exactly.
   A new R version or a change to earlier random code could break the match.
2. **Recursive partitioning (decided).** The text says the fraction of Cultivar 1
   "increases to .9666"; the output shows 0.9661. The text is unchanged and a
   marked editor's note follows it.

## Classification: code changed so that it runs

1. `wine` is read from the local `wine.data` instead of the course URL.
2. Added `library(MASS)` before the first use of `lda`.
3. `vlda(...)` is now `tt = vlda(...)` then `tt`. The next step computes the error
   from `tt`, which otherwise still holds the earlier k=1 table.
4. The same change for `table(apply(pred.rpart, ...))`, for the same reason.
5. `rped.rpart` is now `pred.rpart` (typo).
6. Removed a repeated `tbls` line.
7. Added a hidden `set.seed(154)` before `vlda`, so builds are repeatable.
8. The two pasted plot images are replaced by the plots the code draws.

## The R Language: text no longer matches (decided)

The text is unchanged. A marked editor's note follows each of these.

1. **Factors.** The text says `read.table` "will automatically turn all the
   character variables that it reads into factors". R 4.0 (2020) changed this:
   `stringsAsFactors` is now `FALSE` by default.
2. **Naming the counts column.** The text says of `as.data.frame(table(movies['weekday']))`
   that "this doesn't name the first column appropriately". Current R does name it
   `weekday` (his output shows `Var1`), so the renaming step has no effect.
3. **Row number.** The text says "The `142` at the beginning of the line". With the
   published `world.txt`, the USA is row 141.
4. **Number of movies.** The text says "around 700"; `movies.txt` has 1000.

No copy of `world.txt` or `movies.txt` in his files matches all his printed output,
so some counts and means differ slightly. The text does not quote those numbers.

## The R Language: decided

1. **`aggall.r`.** `data/aggall.r` is the first version printed in the notes, without
   `na.rm=TRUE`, because the text depends on the `NA` it produces. The corrected
   version, `data/aggall-fixed.r`, is loaded in a hidden cell where the text uses
   `edit`, which cannot run in a build.

## The R Language: code changed or not run

1. `world`, `conts` and `movies` are read from local files instead of the course URL.
2. Timings (`system.time`) and the days until the midterm are his printed output, not
   run: the text quotes them and they would change on every build.
3. `edit(...)` calls, and calls on made-up files (`my.data`, `filename`), are not run.
   His printout of `read.csv` is also kept as text.
4. Fixed typos: a missing quote in `main='Literacy by Continent'` and a missing `)` in
   the second `movies$month = factor(...)`.
5. Removed the second of two `aggregate` calls, which used `Rank`; the column is `rank`.
6. Repeated the `plot` line before `legend`, which needs its plot in the same cell.
7. Added a hidden `set.seed(133)` before the 10 million random numbers.
8. The plot with labelled countries is his image, since `identify` needs a mouse.
9. The 154 rows from `subset(world,select=income:military)` are hidden, as in the notes.
10. The "Read 7 items" message from `scan` is not shown.

## Regular Expressions: code and text disagree (decided)

The text is unchanged. A marked editor's note follows each of these.

1. **Meaning of `*`.** The section "How matches are found" twice describes `*` as "one or
   more". The table earlier on the page correctly says "zero or more".
2. **Line number.** The text says "the lines from 550 on"; the code uses line 536.
3. **Tagged expressions.** The text says `sub` and `gsub` are "the only functions that can
   deal with these tagged expressions". R now also has `regexec` with `regmatches`.
4. **Dates as factors.** The text says R has stored the `Date` column "as a factor". Since
   R 4.0 it would be a character column. The fix he gives still works.

## Regular Expressions: web pages that are gone (decided)

The baseball, IMDb, Yahoo Finance and Google examples keep his printed transcripts and are
not run, so changing their code does not change the output. No matching saved copies were found in his files. The Internet Archive lists
copies of only the IMDb and Yahoo quote pages, from October to December 2011, with
different contents from his examples. The functions he defines are run, but not called,
except for the `plothistory('aapl','Last')` error, which needs no network.

## Regular Expressions: code changed

1. `schedule.html` is read from a local copy. `data/schedule.html` is his Spring 2009
   schedule (`schedule-spring2009.html`), whose links match his printed list. The page
   shows the whole list, where the notes cut it short.
2. The AAPL plot is his image.

## Graphics: code and text disagree (decided)

The text is unchanged. A marked editor's note follows each of these.

1. **Colons.** The text says map regions with several polygons "will always contain
   semicolons". The code and output use colons (`:`).
2. **Date variables.** The text says "convert the `Month` and `Date` variables"; the
   columns are `Month` and `Day`.
3. **Notched boxplots.** The text says they "are not currently available using `bwplot`".
   Current lattice has them (`notch=TRUE`).
4. **Year groups for the movies.** The labels do not match the cut points: 1980 falls in
   "1937-1979" and 1985 in "1980-1984" (9 and 10 movies).

## Graphics: code changed

1. Data files are read from local copies.
2. Plots built up in several steps repeat the first step, because each cell starts a new
   plot: `plot` before `points`, `par(mfrow=c(4,2))` before `sapply`, `map` before `title`.
3. Fixed an extra `)` in the first `xyplot` call.
4. Hidden cells enlarge the drawing area for the 4x2 grid and the 51-state plots, and stand
   in for `readline`, which would wait for someone to press Enter.
5. His page shows the continent chart again where the movie bar charts belong. The live
   plot is the right one.
6. `sapply(..., twoplot)` now prints `NULL`s; older R returned axis positions. The plots are drawn
   by a second, hidden call inside `invisible()`, so that the page does not show them.

## Spreadsheets and Databases: code and text disagree (decided)

The text is unchanged except for the server name (below). A marked editor's note follows this.

1. **`read.xls`.** The text recommends `read.xls` from `gdata`. Version 3.0.0 of `gdata`
   (2023) removed it. `readxl::read_excel` reads the same file and gives the same 203 schools.

## Spreadsheets and Databases: code changed or not run

This is a separate chapter in his LaTeX (it starts partway through `db1a.tex`).

1. His SQLite queries run live, in SQLite, on a separate page, `albums-sql.md`, and are
   embedded in the chapter. That page is built but not listed in the contents. All counts
   and totals he printed are unchanged. Where a query has no `ORDER BY`, rows can come in a
   different order, so the `LIMIT 200,10` examples show other albums. Results appear as
   tables, so the display commands (`.width`, `.mode`, `.header`) are left out.
2. His first `sqlite3` session also runs live, on `albums-shell.md`, which uses a bash kernel
   to run the real program. `.schema Track` was added: the command and its first lines are
   missing from his transcript.
3. Kept as printed, not run: the MySQL sessions and connection, `read.xls`, and the
   Windows-only `RODBC` example.
4. The R examples written for MySQL use the SQLite copy, whose `Album` table has no `year`
   column. Ties come out in a different order in some results.
5. The name of the real MySQL server is replaced by `mysql.example.edu`, in the text and in
   the printed sessions. The user name and password are as he printed them.
6. A hidden cell loads `sqldf`; another deletes the `world.csv` the page writes.

## Unix

Nothing on this page is run. Two table entries were damaged when the LaTeX was typeset, and
now show what his source says: `[^...]` and `{string-1,string-2,string-3}`.

## Cluster Analysis: code and text disagree (decided)

The text is unchanged. A marked editor's note follows each of these.

1. **Type of deviation.** The text says "dividing by the mean average deviation". The code
   uses `mad`, the median absolute deviation, which an earlier section names correctly.
2. **Three or four clusters.** The text says "the first cluster for the four cluster
   solution"; the code uses `groups.3`. The first cluster is the same 8 cars in both.
3. **Ward's method.** The text suggests `method=ward`. R renamed it: `"ward"` still works
   but now means `"ward.D"`, and `"ward.D2"` was added.
4. **`hclust` and `agnes`.** The text says they may differ noticeably with average distance,
   because `hclust` takes a shortcut. In current R they give the same merge heights
   (within 1e-14) on both his data sets. For Ward's method, `agnes` matches `"ward.D2"`
   and differs from `"ward.D"`.
5. **`daisy`.** The text says it "will automatically perform standardization". It does so
   only with `stand=TRUE`.

## Cluster Analysis: code changed

1. A hidden cell rebuilds `world1` from "The R Language" and loads `lattice` for `splom`.
2. The notes show the two `agnes` plots without the commands. Hidden code draws them.
3. The silhouette plot he marks "(not shown)" is run, but not shown.
4. Removed a repeated `cars$Car[cars.pam$id.med]` line.
5. The "Hit <Return>" prompt is kept as text.
6. Some plots are drawn larger so their labels fit.

## XML: code and text disagree (decided)

The text is unchanged. A marked editor's note follows each of these.

1. **Tag names.** The text says they "can contain only letters and numbers". XML also allows
   underscores, hyphens and periods, and the weather example uses names like `temp_f`.
2. **Function name.** The text says `xmlGetElementsByTagName`; the function, used correctly in
   the code, is `xmlElementsByTagName`.
3. **Weather example.** The service still exists, but his code cannot read it: the address now
   redirects to a secure (https) one. Changing `xmlTreeParse(url)` to
   `xmlTreeParse(readLines(url))` makes it work.

## XML: code changed or not run

1. `plant_catalog.xml` and `counties.gml` are read from local copies.
2. The weather examples keep his printed output and are not run: the results change every
   hour, and a build should not depend on another site. `getweather` is defined, not called.
3. Removed a repeated `names(root)` line. The single-county listing is his shortened version.
4. `names()` now prints labels above the values, and nodes print more compactly.

## Programming

No disagreements between the code and the text.

1. `world2.txt` and `bmi.tab` are read from local copies.
2. Random examples (the sorted data frame, the merged data frames, the test scores) use a
   hidden `set.seed(133)`. The notes give no seed, so the values differ from his.
3. Added `head(all)` after `all = Reduce(merge,twenty)`. The notes show six rows of output,
   but the assignment alone prints nothing.
4. The first table of means and medians shows North America's income, where his has `NA`.
   His own later tables have the same values as ours.
5. `sapply(answer,class)` now prints a list, because since R 4.0 a matrix also has the class
   `array`.
6. `bmi.tab` has one row per girl per visit, with a study ID, race and BMI (about 2,500 IDs).
   It is not confirmed that it may be redistributed, so it is listed in `.gitignore`. On
   2026-12-21 it could also be downloaded from Phil's old course pages (`~spector/s133/data/`).

## Random Numbers and Simulations

Code and text disagree (decided). The text is unchanged. Marked editor's notes cover each of
these (1 and 2 share one note):

1. `t.power1` never uses its `var.equal` argument: it isn't passed on to `t.test`, so both
   calls run Welch's test. With the same seed the two give identical results. The text says of
   the two results "There does seem to be an improvement, but not so dramatic"; the difference
   is only random variation. With the argument passed on (40,000 simulations per size, keeping
   his rejection rule), the power without and with Welch's adjustment is 0.195 and 0.179 for
   n=10, 0.389 and 0.377 for n=20, 0.811 and 0.807 for n=50, 0.986 and 0.986 for n=100. So
   Welch's test has slightly lower power here, not higher.
2. `t.power1` rejects when the p-value is below .025 or above .975. `t.test` already returns a
   two-sided p-value, so the usual rule is p < .05. His rule still gives about 5% Type I error,
   but understates the power: for n=10 with Welch, 0.179 against 0.259.
3. The text says "less than 40 or greater than 60" gives a Type I error "as close to 5% as is
   possible". The exact values are 3.5% for that region and 5.7% for "less than 41 or greater
   than 59", so the second is closer. The first is the closest that doesn't exceed 5%.

`random4.tex` (March 2010) also has Phil's own fix for item 1: its `t.power1` passes
`var.equal=var.equal` to `t.test`. The master file, `all2011.tex`, uses `random2a.tex` (April
2011), which lacks it. His results with the fix are 0.1867 without Welch's adjustment and 0.1804
with it for n=10, and 0.2007 and 0.1714 in the table. The sentence about an improvement is the
same in both files, so it disagrees with the fixed code too.
Decided: the page uses his fixed `t.power1`, and the note says so.

Code changed or not run:

1. Hidden seeds: `set.seed(140)` at the start and `set.seed(382)` before the t-tests. They were
   chosen from many so that the results agree with the text (for example "about 13%", "about a
   16% chance", "over 300 samples"). The notes give no seeds, so the values differ from his.
2. Added `sizes = c(10,20,50,100)`, which `random2a.tex` leaves out. The line is in Phil's
   `random4.tex` (line 81), an earlier copy of this section.
3. Removed a repeated `range(ts)`.
4. The `plot` line is repeated with `lines(density(ts))`, because each cell starts a new plot.
5. The second `t.test(x,y)` shows the same data as the first. His printed output came from
   different data.
6. `names(ttest)` now includes `stderr`, added in a later version of R.

## Graphical User Interfaces (GUIs)

Code and text disagree (decided). The text is unchanged. A marked editor's note follows each of
these:

1. "Checkbuttons": the comment `# or bvars = rep(list(tclVar('0')),length(bvars))` would not
   work as an alternative. All the boxes would share one variable, so ticking one ticks them
   all, and `bvars` doesn't exist yet (it should be `length(choices)`).
2. "Using Images": `setwd(file.choose())` gives an error once a file is chosen, because `setwd`
   needs a folder. `setwd(dirname(file.choose()))` works.
3. "Using Images": the text says only GIF images can be displayed. The Tcl/Tk 8.6 used now also
   reads PNG files, but still not JPEG.
4. "Plotting": "The fraction for the first distribution will just be 1 minus the fraction for
   the first distribution" should end with "the second distribution". The code is right.
5. "Fonts and Colors": the text gives the default font as bold Helvetica. Newer versions of Tk
   use the system's standard font, not bold.

Code changed or not run:

1. The windows are drawn by his code during the build, on a virtual screen, and the pictures are
   taken then. Hidden cells type into the fields and press the buttons (`tools/gui.R`). The
   pictures have no title bars, because there is no window manager.
2. Hidden `set.seed(133)` where random numbers are used.
3. A hidden stand-in for `tkgetOpenFile` picks `pima-indians-diabetes.data` in the real file
   chooser. The folder shown is a temporary one, so that no account name appears.
4. Not run: `mogrify`, the `picture.gif` and `otherimage` fragments, and `setwd(file.choose())`.
5. `movies` is read from `movies.txt` in a hidden cell. His has two more columns, year and day.
6. The master file marks "CGI Programming with R" as a separate chapter that starts partway
   through `cgi0a.tex`. It has its own page, `cgi.md`.

## CGI Programming with R

Code and text disagree (decided). The text is unchanged. Marked editor's notes cover 1 to 4, and
items 3 and 4 of the next list; 5 is only recorded here. His other copies of these files have the same text:

1. "Web Servers": current browsers don't show the reply from `webecho`. It sends the text back
   without an HTTP status line, which they no longer accept (Chrome: `ERR_INVALID_HTTP_RESPONSE`).
   It works if the reply starts with `HTTP/1.1 200 OK`, a `Content-Type: text/plain` line and a
   blank line.
2. "CGI Scripting": `cat('Here's my title')` is a syntax error, because of the apostrophe.
   `cat("Here's my title")` works.
3. "CGI Scripting": `CGIwithR` was removed from CRAN, so `install.packages` can't find it.
4. "Hidden Variables": the text says the second section runs when "a `dataframe` variable is
   specified". In the code the variable is `dataset`, as in the rest of that sentence.
5. "Outgoing HTTP Headers": the example cookie expires on "Monday, 09-May-10", which was a Sunday.

Code changed or not run:

1. Nothing on this page runs during the build. The code, output and browser pictures are his.
   All his R programs except `webecho` were run once with stand-ins for the `CGIwithR` functions.
   They work, and the wine summaries match his pictures. `webecho` was run with curl and Chrome.
2. Restored the `~` in `http://springer/~s133xx/form1.html`, which LaTeX turns into a space.
3. `webecho` accepts connections from other computers, not only from `localhost`.
4. `doplot.cgi` passes the visitor's input to `load` and into the page unchecked, so it isn't
   safe on a public server.

## Smoothers

Code and text disagree (decided). The text is unchanged. A marked editor's note follows each. His
other copies have the same text:

1. "Spline Smoothers": `wheat.txt` doesn't hold wheat production. Its numbers are the positions of
   the real figures when they are sorted as text, which is what `as.numeric` gives for a factor.
   So production seems to collapse in the 1940s, when it passed 1,000 million bushels ("1,060"
   sorts before "969"). Checked against USDA ERS, Wheat Data, Table 1: all 95 years match that
   order exactly. For example, 1942 is 969 million bushels (95 in the file), 1944 is 1,060 (6)
   and 1981 is 2,785 (60). The text says nothing about the shape of the curve.
   `data/wheat.txt` now has the USDA figures, rounded to millions of bushels.
2. "Locally Weighted Regression Smoothers": the text says `lowess` uses a "(usually quadratic)"
   regression and weights points by "the reciprocal of the residuals". `lowess` fits straight
   lines; `loess` is the one that is quadratic by default. `lowess` weights points by their
   distance, and then gives less weight to points with large residuals.

Code changed or not run:

1. `wheat.txt` is read from a local copy. `wine`, `world` and `cars` are loaded in a hidden cell.
2. The notes show no code for the normal-kernel plot, in any copy. A hidden cell draws it with
   `ksmooth(..., 'normal')`.
3. The three sets of ten plots are drawn by a second, hidden call inside `invisible()`, because
   `sapply` also prints a list of ten `NULL`s.

## Linear Regression

Code and text disagree. The text is unchanged. Marked editor's notes cover 1 to 3 (decided); 4 is
open. His other copies have the same text:

1. "Using the model object": the `predict` example has `OD.Ratio=2,6`, a typing error for
   `OD.Ratio=2.6` (the mean is 2.61). R takes it as 2 and ignores the stray 6, so it gives 12.88.
   With 2.6 it gives 13.02.
2. "The lm command": the text says the fourth default plot is Cook's distance. `plot` now draws
   residuals against leverage instead; `plot(wine.lm,which=1:4)` gives the four he describes.
3. "Comparison of the 3 Methods": `wine.lm` was replaced in "Collinearity" by a model with all
   twelve variables, so the red points come from that model and not from the six-variable one
   that the `gam` section compares with. His own picture used the six-variable model. The two
   plots look almost the same (adjusted R-squared 0.564 and 0.575).
4. "Generalized Additive Models": the text says the wiggly `Alkalinity.ash` curve "may indicate
   oversmoothing". The usual word for a curve that follows the data too closely is
   undersmoothing. A question for a statistician.

Code changed or not run:

1. `wine` is loaded in a hidden cell, and so are `car` and `mgcv`, to hide their messages.
2. The notes show no code for the four `lm` plots or the wine pairs plot. Hidden cells draw them.
3. The six hat-statistic plots are drawn by a second, hidden call inside `invisible()`.
4. `summary(wine.gam)`: the newer `mgcv` calculates the F and p-values differently, so
   `s(Proanthocyanins)` is now just below .05 (0.049, was 0.064). The degrees of freedom,
   R-squared and GCV score are the same.

## Analysis of Variance

Code and text disagree. The text is unchanged. Marked editor's notes cover 1 to 4 (decided); 5 is
open. His other copies have the same text:

1. "Alternatives for ANOVA": the text says months 6, 7 and 8 are very similar but different from
   months 5 and 9. The older `kruskalmc` ranked the 37 missing ozone readings as if they were the
   highest values, and 21 of them are in June. The current version leaves them out. June is then
   not significantly different from any month, and its mean rank is almost the same as
   September's. July and August still differ from May and September.
2. "Multiple Comparisons": the `merge` keeps 11 of the 15 comparisons, here and in his output.
   The other four have their names in the opposite order in the `TukeyHSD` result (`3DOK5-3DOK4`
   and `3DOK4-3DOK5`), so they do not match. Two of the four are significant in Tukey's test.
3. "Multiple Comparisons": the text says "5 varieties of clover" and later "the 6 strains". The
   data has 6. It also says "the country names" where it means the strain names.
4. "Another Example": the text says the low, medium and high values became 1, 2 and 3. In the data
   high is 1, medium is 2 and low is 3. His `factor` labels use the right order.
5. "Alternatives for ANOVA": the text says the log transformation of ozone "didn't really help".
   His picture shows only the leverage plot. The page shows all four, and the upper end of the Q-Q
   plot and the Scale-Location plot look better than before. A question for a statistician.

Code changed or not run:

1. `tt = t.test(Nitrogen~Strain,data=clover)` stops with an error, because a t-test needs exactly
   two groups. The page uses `data=clover[clover$Strain %in% x,]`, as in his `gettprob`; `x`
   is set on the line before and was not used. An editor's note says so.
2. `wine.new2` is never defined in the notes. A hidden cell defines it as
   `lm(Alcohol~Cultivar+Color.intensity+Cultivar:Color.intensity,data=wine)`, which gives his table.
3. The notes show no code for the dotplot, the `wine.aov` and `iron.aov` plots or the
   `summary(ironl.aov)` table. Cells with hidden input make them.
4. `plot` on an `aov` object is drawn as four plots on one page by a hidden call. The fourth is
   the current default, not Cook's distance as in his older pictures.
5. `clover`, `wages` and `wine` are read from local files. `wine` is loaded in a hidden cell.
6. The two sets of random data use `set.seed(1734)`, chosen to fit his axis limits and text.

## Introduction

Code changed or not run:

1. `help(c)`, `?c`, `??combine` and `q()` are shown but not run.
2. Jupyter replaces `q` with its own function, so the listing of `q` comes from a separate R process.

## All pages

- `book.Rprofile` makes the kernel lay plots out at their final size; otherwise legend text
  spills out of its box.
- A hidden cell starts each page that runs code in `data/`, so bare file names work as printed.

## Links (checked December 2026, open)

Links between pages and all images work. These addresses in the text did not:

1. The course links went to `http://www.stat.berkeley.edu/classes/s133/...`, and one to
   `/s133/data/conts.txt`, which are "not found". They now go to
   `https://www.stat.berkeley.edu/~s133/...`, in the text and in the link (decided). The address
   in the code in Regular Expressions (`baseurl`) is as he printed it.
2. `http://www.lavarnd.org` ("Random Numbers") now redirects to a gambling site, and
   `http://swivel.com` (Graphics) is a placeholder page. Both are now in
   backticks, so they are not links (decided).
3. These have gone, and there is no redirect: `calbears.cstv.com` (Regular Expressions),
   `communityhealth.hhs.gov` (Graphics), `mup.asu.edu` (Databases), `students.berkeley.edu`
   (Introduction), `www.sciviews.org/_rgui/tcltk/` (GUIs) and `/cgi-bin/ingrid.cgi` (Unix).

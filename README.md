# Stat 133 notes in MyST

The book runs in its own environment: R, the R packages, the Jupyter kernel and
MyST all come from `pixi.lock`, not from your account or the system.

    pixi run build    # execute the code and write _build/html
    pixi run serve    # preview locally
    pixi run clean    # remove build output and cached results
    pixi run R        # the book's own R session

Install [pixi](https://pixi.sh) first; the first command then installs the
environment into `.pixi/`. Commit `pixi.toml` and `pixi.lock`. To add an R
package, run `pixi add r-NAME`. Don't use `install.packages()`: it bypasses the
lockfile. `pixi update` moves everything to newer versions.

- `book.Rprofile`: options applied to every page's R session
- `data/`: local copies of the data, so nothing is downloaded while building. Use
  common extensions (`.csv`, `.txt`): the theme fails on links to files such as `.data`
- `tools/gui.R`: draws the windows in `guis.md` on a virtual screen (weston and Xwayland, from
  the book's environment) and takes the pictures. Needs glibc 2.34 or later, such as Ubuntu 22.04
- `tools/tex2myst.py`: drafts a page from the LaTeX source, for hand checking

Results are cached by the code on the page. After changing a file in `data/` or
`book.Rprofile`, or updating packages, run `pixi run clean` before building.

Two pages hold code for `databases.md`, which embeds each cell by its label. Edit the code there:

- `albums-sql.md`: the SQL queries, run with the SQLite kernel (`xsqlite`)
- `albums-shell.md`: the `sqlite3` session, run with the bash kernel

`data/bmi.tab` and `data/activity.csv` are left out of version control. They hold individual
measurements (race and BMI, with a study ID or activity level), and we have not confirmed that
they may be redistributed. `programming.md` needs the first and `analysis-of-variance.md` the
second, so the build fails without them. Download them first:

    for f in bmi.tab activity.csv; do curl -sSfL -o data/$f https://www.stat.berkeley.edu/~s133/data/$f; done

`.github/workflows/publish.yml` builds the book on each push to `main`. It publishes the book at
<https://stat133.berkeley.edu/spring-2011/> once the repository is public and Pages is set to use
GitHub Actions. `ISSUES.md` lists where the text and the code disagree, and each change to the code.

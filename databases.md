---
title: Spreadsheets and Databases
kernelspec:
  name: ir
  display_name: R
---

```{code-cell} r
:tag: remove-cell
setwd('data')
world = read.csv('world2.txt',comment='#',na.strings='.')
```

## Spreadsheets

Spreadsheets, in particular the "xls" format used by Microsoft Excel, are one of the most common (if not the most common) methods for transfering data from one organization to another. When you download or receive a spreadsheet, it’s often a good idea to make sure that it really is a spreadsheet. Comma-separated files, which are easily read into spreadsheet programs, are often erroneously labeled “spreadsheets” or “Excel files”, and may even have an incorrect extension of `".xls"`. In addition, Excel spreadsheets are often used to hold largely textual information, so simply finding a spreadsheet that appears to contain data can be misleading. Furthermore, many systems are configured to use a spreadsheet program to automatically open files with an extension of `".csv"`, further adding to the confusion.

For many years, the only reliable way to read an Excel spreadsheet was with Microsoft Excel, which is only available on Windows and Mac OS computers; users on UNIX were left with no option other than finding a different computer. In the last few years, a number of programs, notably `gnumeric` and OpenOffice.org (usually available through the `ooffice` command) have been developed through careful reverse engineering to allow Unix users the ability to work with these files. To insure its advantage in the marketplace, Microsoft doesn’t publish a detailed description of exactly how it creates its spreadsheet files. There are often “secret” ways of doing things that are only known to the developers within Microsoft. Reverse engineering means looking at the way a program handles different kinds of files, and then trying to write a program that imitates what the other program does. The end result of all this is that there are several ways to get the data from spreadsheet files into R.

Spreadsheets are organized as a collection of one or more sheets, stored in a single file. Each of the sheets represents a rectangular display of rows and columns, not unlike a data frame. Unfortunately, people often embed text, graphics and pictures into spreadsheets, so it’s not a good idea to assume that a spreadsheet has the consistent structure of a data frame or matrix, even if portions of it do appear to have that structure. In addition, spreadsheets often have a large amount of header information (more than just a list of variable names), sometimes making it challenging to figure out the correct variable names to use for the different columns in the spreadsheet.

Our main concern will be in getting the information from the spreadsheet into R: we won’t look at how to work with data within Excel.

If you are simply working with a single Excel spreadsheet, the easiest way to get it into R is to open the spreadsheet with any compatible program, go to the File menu, and select Save As. When the file selector dialog appears, notice that you will be given an option of different file format choices, usually through a drop down menu. Choose something like “Tab delimited text”, or “CSV (Comma separated values)”. If any of the fields in the spreadsheet contain commas, tab delimited is a better choice, but generally it doesn’t matter which one you use. Now, the file is (more or less) ready to be read into R, using `read.csv` or `read.delim`. A very common occurence is for fields stored in a spreadsheet to contain either single or double quotes, in which case the `quote=` argument can be used to make sure R understands what you want. Spreadsheets often arrange their data so that there are a different number of valid entries on different lines, which will confuse `read.table`; the `fill=` argument may be of use in these cases. Finally, as mentioned previously, there are often multiple descriptive lines of text at the top of a spreadsheet, so some experimentation with the `skip=` argument to `read.table` may be necessary. Alternatively, you can simply delete those lines from the file into which you save the tab- or comma-delimited data.

As you can see, this is a somewhat time-consuming process which needs to be customized for each spreadsheet. It’s further complicated by the fact that it only handles one sheet of a multi-sheet spreadsheet; in those cases the process would need to be repeated for each sheet. If you need to read a number of spreadsheets, especially ones where you need to access the data from more than one sheet, you need to use a more programmable solution.

R provides several methods to read spreadsheets without having to save them as tab- or comma-delimited files. The first is the `read.xls` function in the `gdata` library. This function uses a Perl program (included as part of the library), that converts the spreadsheet to a comma-separated file, and then uses `read.csv` to convert it to a data frame. In order for this library to work, perl must also be installed on the computer that’s running R. perl will be installed on virtually any Unix-based computer (including Mac OSX), but will most likely not be on most Windows computers (although once perl is installed on a Windows system, the `read.xls` function will work with no problems). However there is a Windows-only package , `xlsReadWrite`, available from CRAN which can both read and write Excel files. (On other platforms, the `dataframes2xls` package provides a `write.xls` function.)

:::{note} Editor's note
`read.xls` has since been removed from the `gdata` package. The `read_excel` function in the `readxl` package reads the same kind of file and does not need Perl.
:::

Another method utilizes a facility known as ODBC (Open DataBase Connectivity), which is a method that allows different programs that handle data to communicate with each other. The ODBC interface uses a query language known as SQL, which we’ll study later, so for now I’ll just describe the use of `read.xls`. (Remember, for just one or two data tables from a spreadsheet, saving as a tab- or comma-delimited file and using the correct `read.table` variant will usually be the easiest route. )

Since `read.xls` does nothing more than convert the spreadsheet to comma-separated form and then call `read.csv`, the guidelines for using it are very similar to the normal use of `read.csv`. The most useful feature of `read.xls` is that it accepts an optional `sheet=` argument, allowing multiple sheets from a spreadsheet file to be automatically read.

As a simple example, consider a spreadsheet with listings for the top 200 educational institutions in the US with respect to the number of postdoctoral students, which I found at <http://mup.asu.edu/Top200-III/2_2005_top200_postdoc.xls>

Here’s a view of how the data looks in the UNIX gnumeric spreadsheet:

![](images/spreadsheet.png)

Here are the first few lines of the file created when I use File-\>Save As, and choose the CSV format:

```
"The Top 200 Institutions--Postdoctoral Appointees
(2005)",,,,,
,,,,,
"Top 50 Institutions
in Postdoctoral Appointees
(2005)","Number of Postdocs","National Rank","Control Rank",,"Institutional
Control"
"Harvard University",4384,1,1,,Private
"Johns Hopkins University",1442,2,2,,Private
"Stanford University",1259,3,3,,Private
"University of California - Los Angeles",1094,4,1,,Public
"Yale University",1012,5,4,,Private
"University of California - San Francisco",1003,6,2,,Public
"University of Washington - Seattle",963,7,3,,Public
"University of California - San Diego",886,8,4,,Public
"Massachusetts Institute of Technology",851,9,5,,Private
"University of Pennsylvania",815,10,6,,Private
"Columbia University",793,11,7,,Private
"University of California - Berkeley",774,12,5,,Public
```

While the data itself looks fine, it’s unlikely that the header information will be of much use. Since there are 7 header lines, I could use the following statements to read the data into R:

```{code-cell} r
fromcsv = read.csv('2_2005_top200_postdoc.csv',header=FALSE,
       skip=7,stringsAsFactors=FALSE)
dim(fromcsv)
```

```{code-cell} r
head(fromcsv)
```

The fifth column can be removed (take a look at the spreadsheet to see why), and we should supply some names to the spreadsheet. One problem with this spreadsheet is that it repeats its header information several times part way through the spreadsheet. These lines will have to be removed manually. The can be identified by the fact that the sixth variable should be either Public or Private, and could be eliminated as follows:

```{code-cell} r
fromcsv = fromcsv[fromcsv$V6 %in% c('Public','Private'),]
```

The fifth variable can be removed by setting it to `NULL`, and the columns can be named.

```{code-cell} r
fromcsv$V5 = NULL
names(fromcsv) = c('Institution','NPostdocs','Rank','ControlRank','Control')
```

Finally, a check of the columns shows that, because of the header problem, the numeric variables explicitly need to be converted:

```{code-cell} r
sapply(fromcsv,class)
```

```{code-cell} r
fromcsv[,c(2,3,4)] = sapply(fromcsv[,c(2,3,4)],as.numeric)
```

A similar procedure could be carried out with `read.xls`, although it might take some experimentation with `skip=` to make things work properly. The only other difference between `read.xls` and `read.csv` for this example is that a space mysteriously appeared at the end of one of the variables when using `read.xls`:

```r
library(gdata)
fromreadxls = read.xls('2_2005_top200_postdoc.xls',stringsAsFactors=FALSE,
       header=FALSE,skip=2)
fromreadxls = fromreadxls[-1,-c(1,6)]
fromreadxls$V7 = sub(' $','',fromreadxls$V7)
fromreadxls = fromreadxls[fromreadxls$V7 %in% c('Public','Private'),]
fromreadxls[,c(2,3,4)] = sapply(fromreadxls[,c(2,3,4)],as.numeric)
names(fromreadxls) = c('Institution','NPostdocs','Rank','ControlRank','Control')
```

## Writing Spreadsheets

As with reading a spreadsheet, one option for writing a spreadsheet is to write out a comma- or tab-separated file, and to use a spreadsheet program to read it and then save it as a “.xls” file. The `write.csv`, and `write.table` functions are useful in this regard. For example, we could create a comma-seperated version of the `world` data frame as follows:

```{code-cell} r
write.csv(world,file='world.csv')
```

```{code-cell} r
:tag: remove-cell
unlink('world.csv')
```

Here’s the result of reading the csv file with a spreadsheet program:

::: {.center}
![](images/worldspr.png)
:::

The `File->Save As` menu would allow saving the spreadsheet in an appropriate format.

To automate the process of writing spreadsheets, the Windows-only `xlsReadWrite` package provides a `write.xls` function; for other operating systems, this function is provided by the `dataframe2xls` package.

## Databases

A database is a collection of data, usually with some information (sometimes called metadata) about how the data is organized. But many times when people refer to a database, they mean a database server, which is similar to a web server, but responds to requests for data instead of web pages.

By far the most common type of database server is known a a relational database management system (RDBMS), and the most common way of communicating with such a database is a language known as SQL, which is an acronym for Structured Query Language. Some examples of database systems that use SQL to communicate with an RDBMS include Oracle, Sybase, Microsoft SQL Server, SQLite, MySQL and Postgres. While there is an SQL standard, each database manufacturer provides some additional features, so SQL that works with one database is not guaranteed to work on another. We’ll try to stick to aspects of SQL that should be available on most SQL based systems.

A Database consists of one or more tables, which are generally stored as files on the computer that’s running the DBMS. A table is a rectangular array, where each row represents an observation, and each column represents a variable. Most databases consists of several tables, each containing information about one aspect of the data. For example, consider a database to hold information about the parts needed to build a variety of different products. One way to store the information would be to have a data table that had the part id, its description, the supplier’s name, and the cost of the part. An immediate problem with this is scheme concerns how we could store information about the relation between products and parts. Furthermore, if one supplier provided many different parts, redundant information about suppliers would be repeated many times in the data table. In the 1970s when database technology was first being developed, disk and memory space were limited and expensive, and organizing data in this way was not very efficient, especially as the size of the data base increased. In the late 1970s, the idea of a relational database was developed by IBM, with the first commercial offering coming from a company which is now known as Oracle. Relational database design is governed by a principle known as normalization. While entire books are devoted to the subject, the basic idea of normalization is to try and remove redundancy as much as possible when creating the tables that make up a data base. Continuing the parts example, a properly normalized database to hold the parts information would consist of four tables. The first would contain a part id to uniquely identify the part, its description, price and an id to identify the supplier. A second table would contain the supplier codes and any other information about the supplier. A third table would contain product ids and descriptions, while the final table would have one record for each part used in each product, stored as pairs of product id and part id. The variables that link together the different databases are refered to as keys, or sometimes foreign keys. Clearly, making sure that there are keys to link information from one table to another is critical to the idea of a normalized data base. This allows large amounts of information to be stored in manageably sized tables which can be modified and updated without having to change all of the information in all of the tables. Such tables will be efficient in the amount of disk and memory resources that they need, which was critical at the time such databases were developed. Also critical to this scheme is a fast and efficient way of joining together these tables so that queries like "Which suppliers are used for product xyz?" or "What parts from Acme Machine Works cost between \$2 and \$4" or "What is the total cost of the parts needed to make product xyz?". In fact, for many years the only programs that were capable of combining data from multiple sources were RDBMSs.

We’re going to look at the way the SQL language is used to extract information from RDBMSs, specifically the open source SQLite data base (<http://sqlite.org>) (which doesn’t require a database server), and the open source MySQL data base (<http://www.mysql.com>) which does. In addition we’ll see how to do typical database operations in R, and how to access a database using SQL from inside of R.

One of the first questions that arises when thinking about databases is “When should I use a database?” There are several cases where a database makes sense:

1.  The only source for the data you need may be an existing database.

2.  The data you’re working with changes on a regular basis, especially if it can potentially be changed by many people. Database servers (like most other servers) provide concurrency, which takes care of problems that might otherwise arise if more than one person tries to access or modify a database at the same time.

3.  Your data is simply too big to fit into the computer’s memory, but if you could conveniently extract just the parts you need, you’d be able to work with the data. For example, you may have hundreds of variables, but only need to work with a small number at at time, or you have tens of thousands of observations, but only need to work with a few thousand at a time.

One of the most important uses of databases in the last ten years has been as back ends to dynamic web sites. If you’ve ever placed an order online, joined an online discussion community, or gotten a username/password combination to access web resources, you’ve most likely interacted with a database. In addition both the Firefox and Safari browsers us SQLite databases to store cookies, certificates, and other information.

There are actually three parts to a RDBMS system: data definition, data access, and privelege management. We’re only going to look at the data access aspect of databases; we’ll assume that a database is already available, and that the administrator of the database has provided you with access to the resources you need. You can communicate with a database in at least three different ways:

1.  You can use a command line program that will display its results in a way similar to the way R works: you type in a query, and the results are displayed.

2.  You can use a graphical interface (GUI) that will display the results and give you the option to export them in different forms, such as a comma-separated data file. One advantage to these clients is that they usually provide a display of the available databases, along with the names of the tables in the database and the names of the columns within the tables.

3.  You can use a library within R to query the database and return the results of the query into an R data frame. For use with MySQL library, the `RMySQL` library is available for download from CRAN; for SQLite, the `RSQLite` package is available. When you install either, the `DBI` library, which provides a consistent interface to different databases, will also be installed.

It’s very important to understand that SQL is not a programming language – it’s said to be a declarative language. Instead of solving problems by writing a series of instructions or putting together programming statements into functions, with SQL you write a single statement (query) that will return some or all of the records from a database. SQL was designed to be easy to use for non-programmers, allowing them to present queries to the database in a language that is more similar to a spoken language than a programming language. The main tool for data access is the select statement. Since everything needs to be done with this single statement, descriptions of its syntax can be quite daunting. For example, here’s an example that shows some of the important features of the select statement:

```sql
SELECT columns or computations
       FROM table
       WHERE condition
       GROUP BY columns
       HAVING condition
       ORDER BY column [ASC | DESC]
       LIMIT offset,count;
```

(The keywords in the above statement can be typed in upper or lower case, but I’ll generally use upper case to remind us that they are keywords.) MySQL is case sensistive to table and column names, but not for commands. SQLite is not case sensitive at all. SQL statements always end with a semi-colon, but graphical clients and interfaces in other languages sometimes don’t require the semi-colon. Fortunately, you rarely need to use all of these commands in a single query. In fact, you may be able to get by knowing just the command that returns all of the information from a table in a database:

```sql
       SELECT * from table;
```

## Working with Databases

When you’re not using a graphical interface, it’s easy to get lost in a database considering that each database can hold multiple tables, and each table can have multiple columns. Three commands that are useful in finding your way around a database are:

| MySQL                    | SQLite                   |
|:-------------------------|:-------------------------|
| `S`HOW DATABASES;        | .databases               |
| SHOW TABLES IN database; | .tables                  |
| SHOW COLUMNS IN table;   | pragma table_info(table) |
| DESCRIBE table;          | .schema table            |

For use as an example, consider a database to keep track of a music collection, stored as an SQLite database in the file `albums.db`. We can use the commands just shown to see how the database is organized. In class, I sometimes used some of the graphical SQLite clients that are mentioned on the Class Resources page. Here, I’m using the UNIX command-line client called `sqlite3`:

::::{div}
:class: shell-result
:::{embed} #sql-session
:remove-input: false
:::
::::

Studying these tables we can see that the organization is as follows: each track in the `Track` table is identified by an artist id (`aid`) and an album id (`alid`). To get the actual names of the artists, we can link to the `Artist` database through the `aid` key; to get the names of the albums, we can link to the `Album` table through the `alid` key. These keys are integers, which don’t take up very much space; the actual text of the album title or artist’s name is stored only once in the table devoted to that purpose. (This is the basic principle of normalization that drives database design.) The first thing to notice in schemes like this is that the individual tables won’t allow us to really see anything iteresting, since they just contain keys, not actual values; to get interesting information, we need to join together multiple tables. For example, let’s say we want a list of album titles and artist names. We want to extract the `Name` from the `Artist` table and combine it with `Title` from the `Album` table, based on a matching value of the `aid` variable:

::::{div}
:class: sql-result
:::{embed} #sql-join
:remove-input: false
:::
::::

Queries like this are surprisingly fast – they are exactly what the database has been designed and optimized to acheive.

There are a few conveniences that you can use in SQL to save typing and improve the appearance of the output. You can use the `AS` keyword to provide an alternative name for a database for use within a query, or to rename a column so that it will display with a different heading. The previous query could have been written:

::::{div}
:class: sql-result
:::{embed} #sql-join-as
:remove-input: false
:::
::::

Note the new headings that appear in the output. The `LIMIT` keyword allows you to display just some of the results. Given a single number, it prints that many lines starting from the beginning; given two numbers it starts at the first number and prints as many records as specified in the second number. Combining two data sets in this way is a very common operation, known as an inner join. An alternative way of expressing the query we’re looking at would be as follows:

::::{div}
:class: sql-result
:::{embed} #sql-inner-join
:remove-input: false
:::
::::

When the two tables being joined share exactly one common column (key), the operation is sometimes known as a natural join. Since this is the case with the `Album` and `Artist` tables, yet another way to express the query is

::::{div}
:class: sql-result
:::{embed} #sql-natural-join
:remove-input: false
:::
::::

Note that if the key used to join two tables does not have the same name in each of the tables, you must use the previous method that specifies the matching condition in the `WHERE` clause.

SQL provides some convenient facilities for aggregating values based on counts, sums, averages and minimums and maximums, through the `COUNT`, `SUM`, `AVG`, `MIN` and `MAX` functions. To find the number of records that match a certain condition, the expression `COUNT(*)` can be used. For example, to find the number of observations in the `Track` data set, we could use:

::::{div}
:class: sql-result
:::{embed} #sql-count
:remove-input: false
:::
::::

To count how many tracks were longer than 1000, we could use

::::{div}
:class: sql-result
:::{embed} #sql-count-where
:remove-input: false
:::
::::

To find the track with the longest length in the `Track` table, we could try:

::::{div}
:class: sql-result
:::{embed} #sql-max
:remove-input: false
:::
::::

This gives us the length of the maximum track, but not its title. The easiest way to get around this is to use a subquery. In SQL, a subquery is a `SELECT` statement surrounded by parentheses. You can use the values returned by the subquery in `WHERE` or `HAVING` clauses. So to find the track with the maximum length, we could use

::::{div}
:class: sql-result
:::{embed} #sql-max-title
:remove-input: false
:::
::::

Of course, this query would be more useful if we knew the name of the album and artist that the track came from:

::::{div}
:class: sql-result
:::{embed} #sql-max-album
:remove-input: false
:::
::::

When you construct queries like this, it’s extremely important to list *all* of the `WHERE` conditions that need to be satisfied to avoid getting meaningless duplicate records.

As another example of a subquery, suppose we want to count how many albums we have for each artist, and then tabulate how many artists there are with one album, two albums, three albums, and so on. The first part is fairly easy:

::::{div}
:class: sql-result
:::{embed} #sql-albums-per-artist
:remove-input: false
:::
::::

We can use this result as a subquery to see the distribution of albums per artist:

::::{div}
:class: sql-result
:::{embed} #sql-album-counts
:remove-input: false
:::
::::

When using subqueries in this way, some databases may require that the subquery is given an alias. In such a case, a query like the following could be used:

::::{div}
:class: sql-result
:::{embed} #sql-album-counts-alias
:remove-input: false
:::
::::

One of the most useful features of SQL is that it can summarize large data sets, producing a smaller result set that can be more easily handled by other programs. For example, suppose we are interested in the total length (in seconds) of the tracks on each album. Instead of processing all the tracks outside of the database, we can create a summarized version of the database that has the lengths already summarized. Very few programs can operate on databases as fast as SQL, so operations like this can save lots of processing time. To perform operations like this we can use the `GROUP BY` clause:

::::{div}
:class: sql-result
:::{embed} #sql-total-time
:remove-input: false
:::
::::

Once again, the results would probably be more useful with the title of the album and the artist included. In this example, we can also sort them by the total time of the album:

::::{div}
:class: sql-result
:::{embed} #sql-total-time-names
:remove-input: false
:::
::::

In this particular example, instead of processing the 53000 or so tracks outside of SQL, we’ve reduced what we have to work with to around 5000 records, which could make the overall processing much faster. Exactly which aggregation functions will be available depends on the database you’re using.

## Regular Expressions in SQL

For things like partial matching of strings, all flavors of SQL provide the `LIKE` operator, which allows limited wildcard matching. With the `LIKE` operator the percent sign (`%`) stands for 0 or more characters, and the underscore (`_`) stands for exactly one. Many modern databases (MySQL included) provide the `RLIKE` operator, which uses regular expressions. For the remainder of these examples, we’ll use the MySQL database running on `mysql.example.edu`. We’ll write a regular expression to find all the artists who have exactly three words in their names.

```
mysql.spector$ mysql -u stat133 -p albums
Enter password: 
Reading table information for completion of table and column names
You can turn off this feature to get a quicker startup with -A

Welcome to the MySQL monitor.  Commands end with ; or \g.
Your MySQL connection id is 11
Server version: 5.0.51a-3ubuntu5.4-log (Ubuntu)

Type 'help;' or '\h' for help. Type '\c' to clear the buffer.

mysql> SELECT name FROM Artist
    ->    WHERE name RLIKE '^[A-Za-z]+ [A-Za-z]+ [A-Za-z]+$';
+----------------------------------+
| name                             |
+----------------------------------+
| Mary Lou Williams                | 
| Dexter Gordon Quartet            | 
| Modern Jazz Septet               | 
| Eddie South Trio                 | 
| Gerry Mulligan Tentette          | 
| Bill Harris rarities             | 
| Jimmy Heath Sextet               | 
| Horae Parlan Trio                | 
```

Note that in order to access the MySQL database, a username and password needed to be used.

If you look at the original definition of the `SELECT` statement, you’ll notice the `HAVING` clause which we have not yet covered. The basic difference between `HAVING` and `WHERE` is that, due to the timing of operations in the database, we can’t use computed variables (like `SUM` and `AVG`) in the `WHERE` clause, but you can in the `HAVING` clause. Suppose we wanted to find the artists for which there were more than five albums in the database. A first try might be as follows:

```
mysql > SELECT aid,COUNT(aid) as count FROM Album 
     -> WHERE count > 5
     -> GROUP BY aid; 
ERROR 1054 (42S22): Unknown column 'count' in 'where clause'
```

Since the `WHERE` clause doesn’t have access to columns you’ve created through computations, MySQL can’t find the computed variable (`count`). To fix this, add a `HAVING` clause after the `GROUP BY` clause:

```
mysql> SELECT aid,COUNT(aid) as count FROM Album
    ->    GROUP BY aid
    ->    HAVING count > 5;
+------+-------+
| aid  | count |
+------+-------+
|    0 |     6 | 
|   14 |     6 | 
|   20 |     9 | 
|   24 |     6 | 
|   40 |    15 | 
|   74 |     6 | 
|   92 |     6 | 
|  101 |     6 | 
|  107 |     9 | 

       . . .
```

Of course, queries like this are infinitely more useful if the bring in the relevant information from other tables:

```
mysql> SELECT ar.name as Artist,COUNT(al.alid) AS count
    ->      FROM Artist as ar, Album as al
    ->      WHERE ar.aid = al.aid
    ->      GROUP BY al.aid HAVING count > 5;
| Abdullah Ibrahim                 |     6 | 
| Ahmad Jamal                      |     9 | 
| Al Cohn                          |     6 | 
| Al Haig                          |    15 | 
| Andre Previn                     |     6 | 
| Anita O'Day                      |     6 | 
| Archie Shepp                     |     6 | 
       . . .
```

## Accessing databases in R

To provide consistent access to different databases, R uses an intermediate layer of communication known as the DBI (Data Base Interface) library. As we’ve seen before, different commands are necessary to get information about different databases, so the DBI layer provides a set of routines that will work identically for all databases. Some of these routines are described in the following table.

|  |  |
|:---|:---|
| `dbConnect` | connect to a database |
| `dbDisconnect` | close the connection to a database |
| `dbExistsTable` | returns TRUE or FALSE |
| `dbGetQuery` | send a query to the database and get the results |
| `dbListTables` | shows all the tables in a database |
| `dbListFields` | shows the names of columns in a database |
| `dbSendQuery` | send a query to the database and use `fetch` to get results |
| `dbWriteTable` | stores a data frame in a database |

To let the DBI layer know what type of database you are using, you pass a string (like `'MySQL'` or `'SQLite'`) to the `dbDriver` function. This will return an object which can be passed to `dbConnect` to make a connection to the database. `dbConnect` returns a connection object which is passed to all the other routines so that they can communicate with the database you are using.

For example, to connect to the `albums` SQLite database, we’d use the following statements:

```{code-cell} r
library(RSQLite)
drv = dbDriver('SQLite')
con = dbConnect(drv,db='albums.db')
```

Since SQLite doesn’t require a database server, you can easily create SQLite databases using `dbWriteTable`. For very large data sets, you can process the data in chunks, using the `append=` option of `dbWriteTable`.

To use MySQL, you must have a valid username and password. For the MySQL database running on `mysql.example.edu`, you’d need to use the following statements:

```r
drv = dbDriver('MySQL')
con = dbConnect(drv,dbname='albums',user='stat133',pass='T0pSecr3t')
```

If you’re using an SCF machine, you’d need to specify a hostname (`mysql`) when connecting; for non-SCF machines, you would set up an SSH tunnel and use a hostname of `'127.0.0.1'`.

Once you get the connection object from `dbConnect` you can use it repeatedly to make as many queries as you need, and the functions you use are the same, regardless of the nature of the underlying database.

It’s up to you to decide how much of the work you want to do through the database, and how much you’ll do in R. For example, suppose we want to find albums in the albums database whose total time (sum of the `length` variable in the `Track` table) is between 2400 and 2700 seconds, displayed in descending order of total time.

One approach (after loading the library and making the connection to the database) would be to do all the work in the database. Notice that this may be your only option if the database you’re dealing with is too large to fit into R.

```{code-cell} r
albums = dbGetQuery(con,statement='SELECT al.title,ar.name,SUM(tr.length) AS tot
                        FROM Album AS al,Artist AS ar,Track AS tr
                        WHERE tr.alid = al.alid AND tr.aid = ar.aid AND tr.aid = al.aid
                        GROUP BY tr.alid
                        HAVING tot BETWEEN 2400 AND 2700 ORDER BY tot DESC')
head(albums)
```

It’s usually most convenient to spread out the query over multiple lines, but the entire query could be passed as one long string. The `dbGetQuery` function gets the results of the query and puts them into a data frame, in this case called `albums`.

Another way to find the albums with total time between 2400 and 2700 would be to use SQL to get the total time of all the albums, and then use the `subset` function in R to get the ones in the desired time range:

```{code-cell} r
albums = dbGetQuery(con,statement='SELECT al.title,ar.name,
                        SUM(tr.length) AS "Total Time"
                        FROM Album AS al,Artist AS ar,Track AS tr
                        WHERE tr.alid = al.alid AND tr.aid = ar.aid AND tr.aid = al.aid
                        GROUP BY tr.alid')
myalbums = subset(albums,`Total Time` > 2400 & `Total Time` < 2700)
myalbums = myalbums[order(myalbums$"Total Time",decreasing=TRUE),]
head(myalbums)
```

Here I used a more descriptive name for the total time, namely `Total Time`. Note that, since there’s a space in the variable name, I need to surround it with backquotes (`` ` ``) in the `subset` function, but when I refer to the variable in the `order` function, I used ordinary quotes. Backquotes will work in either case.

At the other end of the extreme, you could read in the entire database and work with it entirely in R. This may not be the wisest approach, because if the database is too large, you may have problems. Working with the data in this way, however will allow us to see the R equivalent of some of the database operations we’ve been studying. Once again, I’m assuming that the `RMySQL` library has been loaded, and a connection object has been obtained through a call to `dbConnect`.

```{code-cell} r
album = dbGetQuery(con,statement="select * from Album")
track = dbGetQuery(con,statement="select * from Track")
artist = dbGetQuery(con,statement="select * from Artist")
```

We now have three data frames in R corresponding to the three data tables in the database. In R, the equivalent of an inner join can be carried out with the `merge` function. You provide `merge` with the data frames you wish to join, and a character string or vector of character strings with the name(s) of the variables that you wish to join them by. In database terminology, these names are the keys for the join. The `merge` function will only accept two data frames, but it can be called repeatedly in case there are more than two data frames that need to be merged.

If there are variables with the same name (other than the keys) in the two data frames to be merged, `merge` will rename them by adding either `.x` or `.y` to the end of the name to tell you which data frame that variable came from. An often easier approach is to rename variables before merging so that all the names (other than the keys) will be unique. In the current example, the variable `title` is in both the `album` data frame and the `track` data frame. Let’s rename the `title` variable in the `album` data frame to `albumname`:

```{code-cell} r
names(album)
```

```{code-cell} r
names(album)[3] = 'albumname'
```

Now we can merge the `album` data frame with the `artist` data frame using `aid` as a key, and then merge the `track` data frame with the album data frame using `alid` as a key.

```{code-cell} r
album = merge(album,artist,by='aid')
track = merge(track,album,by='alid')
head(track)
```

To calculate the total length of tracks, we only need the album and artist names along with the length of each track:

```{code-cell} r
track = track[,c('albumname','name','length')]
```

The rest of the processing is pretty straightforward now that everything is in R:

```{code-cell} r
tot = aggregate(track$length,list(albumname=track$albumname,artist=track$name),sum)
use = tot[tot$x > 2400 & tot$x <= 2700,]
use = use[order(use$x,decreasing=TRUE),]
head(use)
```

Because of the way `merge` operates, ties are resolved differently than in previous examples, but the results are essentially the same.

A different approach illustrates the relationship between factors and the principles of normalization. Since a factor stores each of its levels only once, normalized tables can often be used to form factors in R. Once again, let’s assume that we’ve loaded the `RMySQL` library and obtained a connection object. This time, I’ll trim off the unneeded variables from the `track` data frame before processing:

```{code-cell} r
album = dbGetQuery(con,statement="select * from Album")
track = dbGetQuery(con,statement="select * from Track")
artist = dbGetQuery(con,statement="select * from Artist")
track = track[,c('aid','alid','length')]
names(track) = c('artist','album','length')
track$artist = factor(track$artist,levels=artist$aid,labels=artist$name)
track$album =  factor(track$album,levels=album$alid,labels=album$title)
```

The tables formed in the process of normalizing the database essentially contain the levels and labels of a factor variable in R. Processing the data set is the same as in the previous example:

```{code-cell} r
track$albart = paste(track$album,track$artist,sep='\t')
tot = aggregate(track$length,track['albart'],sum)
aa = strsplit(tot$albart,'\t')
tot$album = sapply(aa,'[',1)
tot$artist = sapply(aa,'[',2)
tot$albart = NULL
use = tot[tot$x > 2400 & tot$x <= 2700,]
use = use[order(use$x,decreasing=TRUE),]
head(use)
```

In practice, the most useful solutions would probably fall in between the extreme of doing everything on the database and doing everything in R.

## Using SQL in R

If you like using SQL, or you see a handy way to get something done using SQL, you can use the `sqldf` package to operate on R data frames using SQL. When you pass a query to the `sqldf` function, it will identify the data frames involved in the query, create a temporary SQLite database, perform the query, and return the results. For example, consider the task of merging two data frames, based on the value of a variable `id`:

```{code-cell} r
:tag: remove-cell
suppressWarnings(suppressPackageStartupMessages(library(sqldf)))
```

```{code-cell} r
data1 = data.frame(id=c(1,4,2,3,5),x=c(7,12,19,15,9))
data2 = data.frame(id=c(2,3,4,1,5),y=c(21,32,29,35,19))
sqldf('select * from data1 natural join data2')
```

## Reading Spreadsheets with the `RODBC` Library

Now that we’ve got the basics of SQL down, we can look at a third option for reading spreadsheets into R, the `RODBC` library. Note that this functionality is only available on Windows and you don’t need a copy of Excel on your computer in order for it to work. The ODBC interface provides access to spreadsheets using SQL as a query language. Here’s a sample session showing how we could read the spreadsheet from the previous example using `RODBC`:

```r
> library(RODBC)
> con = odbcConnectExcel('2_2005_top200_postdoc.xls')
> tbls = sqlTables(con)
> tbls
                                                            TABLE_CAT
1 C:\\Documents and Settings\\spector\\Desktop\\2_2005_top200_postdoc
2 C:\\Documents and Settings\\spector\\Desktop\\2_2005_top200_postdoc
3 C:\\Documents and Settings\\spector\\Desktop\\2_2005_top200_postdoc
4 C:\\Documents and Settings\\spector\\Desktop\\2_2005_top200_postdoc
5 C:\\Documents and Settings\\spector\\Desktop\\2_2005_top200_postdoc
  TABLE_SCHEM          TABLE_NAME   TABLE_TYPE REMARKS
1        <NA>             Sheet1$ SYSTEM TABLE    <NA>
2        <NA>             Sheet2$ SYSTEM TABLE    <NA>
3        <NA>             Sheet3$ SYSTEM TABLE    <NA>
4        <NA>   Sheet1$Print_Area        TABLE    <NA>
5        <NA> Sheet1$Print_Titles        TABLE    <NA>
> qry = paste('select * from ','[',tbls$TABLE_NAME[1],']',sep='')
> postdocs = sqlQuery(con,qry,stringsAsFactors=FALSE)
> head(postdocs)
  F1 The Top 200 Institutions--Postdoctoral Appointees_(2005)   F3 F4 F5 F6
1 NA                                                     <NA>   NA NA NA NA
2 NA Top 50 Institutions\nin Postdoctoral Appointees \n(2005)   NA NA NA NA
3 NA                                       Harvard University 4384  1  1 NA
4 NA                                 Johns Hopkins University 1442  2  2 NA
5 NA                                      Stanford University 1259  3  3 NA
6 NA                   University of California - Los Angeles 1094  4  1 NA
                      F7
1                   <NA>
2 Institutional\nControl
3                Private
4                Private
5                Private
6                 Public
> sapply(postdocs,class)
                                                      F1 
                                               "logical" 
The Top 200 Institutions--Postdoctoral Appointees_(2005) 
                                             "character" 
                                                      F3 
                                               "numeric" 
                                                      F4 
                                               "numeric" 
                                                      F5 
                                               "numeric" 
                                                      F6 
                                               "logical" 
                                                      F7 
                                             "character" 
> dim(postdocs)
[1] 208   7
```

The RODBC interface was able to correctly classify the numeric columns.

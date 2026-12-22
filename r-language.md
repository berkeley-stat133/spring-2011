---
title: The R Language
kernelspec:
  name: ir
  display_name: R
---

```{code-cell} r
:tag: remove-cell
setwd('data')
```

## Data in R

While R can handle many types of data, the three main varieties that we’ll be using are numeric, character and logical. In R, you can identify what type of object you’re dealing with by using the `mode` function. For example:

```{code-cell} r
name = 'phil'
number = 495
happy = TRUE
mode(name)
```

```{code-cell} r
mode(number)
```

```{code-cell} r
mode(happy)
```

Note that when we enter character data, it needs to be surrounded by quotes (either double or single), but the symbols `TRUE` and `FALSE` (without quotes) are recognized as values of a logical variable.

Another important characteristic of an object in R is its class, because many functions know how to treat objects of different classes in a special way. You can find the class of an object with the `class` function.

## Vectors

Occasionally it may be useful to have a variable (like `name` or `happy` in the above example) to have only a single value (like `'phil'` or `TRUE`), but usually we’ll want to store more than a single value (sometimes refered to as a scalar) in a variable. A vector is a collection of objects, all of the same mode, that can be stored in a single variable, and accessed through subscripts. For example, consider the minimum temperature in Berkeley for the first 10 days of January, 2006:

```
50.7 52.8 48.6 53.0 49.9 47.9 54.1 47.6 43.6 45.5
```

We could create a variable called mintemp as follows:

```{code-cell} r
mintemp = c(50.7,52.8,48.6,53.0,49.9,47.9,54.1,47.6,43.6,45.5)
```

The `c` function is short for catenate or combine, and it’s used to put individual values together into vectors. You can find the number of elements in a vector using the `length` function.

Once you’ve created a vector, you can refer to the elements of the vector using subscripts. Numerical subscripts in R start at 1, and continue up to the length of the vector. Subscripts of 0 are silently ignored. To refer to multiple elements in a vector, simply use the `c` function to create a vector of the indexes you’re interested in. So to extract the first, third, and fifth values of the `mintemp` vector, we could use:

```{code-cell} r
mintemp[c(1,3,5)]
```

If all of the subscripts of an object are negative, R will ignore those values, and use just the remaining elements. To extract all of the elements of `mintemp` except the first and last (tenth), use:

```{code-cell} r
mintemp[-c(1,10)]
```

In most programming languages, once you’re dealing with vectors, you also have to start worrying about loops and other programming problems. Not so in R! For example, suppose we want to use the conversion formula $$C = 5/9 (F - 32)$$ to convert our Fahrenheit temperatures into Celsius. We can act as if mintemp is just a single number, and R will do the hard part:

```{code-cell} r
mintempC = 5/9 * (mintemp - 32)
mintempC
```

In fact, most similar operations in R are vectorized; that is they operate on entire vectors at once, without the need for loops or other programming.

There are some shortcuts to generate vectors. The colon operator lets you generate sequences of integers from one value to another. For example,

```{code-cell} r
x = 1:10
x
```

For more control, see the help page for the `seq` function.

You can repeat values using the `rep` function. This function is very flexible; if called with scalars, it does the obvious:

```{code-cell} r
rep(5,3)
```

with a vector and a scalar, it creates a new vector by repeating the old one:

```{code-cell} r
y = 3:7
rep(y,3)
```

Finally, if you call `rep` with two equal length vectors, it repeats the elements of the first vector as many times as the corresponding element of the second vector:

```{code-cell} r
rep(1:4,c(2,3,3,4))
```

One surprising thing about vectors in R is that many times it will carry out an operation with two vectors that aren’t the same size by simply recycling the values in the shorter vector. For example, suppose we try to add a vector with four numbers to one with just two numbers:

```{code-cell} r
c(1,2,3,4) + c(1,2)
```

Notice that, for the two last elements, it simply recycled the 1 and 2 from the second vector to perform the addition. R will be silent when things like this happen, but if the length of the larger vector isn’t an even multiple of the length of the smaller vector, R will print a warning:

```{code-cell} r
c(1,2,3,4) + c(1,2,3)
```

It’s possible to provide names for the elements of a vector. Suppose we were working with purchases in a number of states, and we needed to know the sales tax rate for a given state. We could create a named vector as follows:

```{code-cell} r
taxrate = c(AL=4,CA=7.25,IL=6.25,KS=5.3,NY=4.25,TN=7)
taxrate
```

To add names to a vector after a fact, you can use the `names` function:

```{code-cell} r
taxrate = c(4,7.25,6.25,5.3,4.25,7)
taxrate
```

```{code-cell} r
names(taxrate) = c('AL','CA','IL','KS','NY','TN')
taxrate
```

If you have a named vector, you can access the elements with either numeric subscripts or by using the name of the element you want:

```{code-cell} r
taxrate[3]
```

```{code-cell} r
taxrate['KS']
```

One of the most powerful tools in R is the ability to use logical expressions to extract or modify elements in the way that numeric subscripts are traditionally used. While there are (of course) many cases where we’re interested in accessing information based on the numeric or character subscript of an object, being able to use logical expressions gives us a much wider choice in the way we can study our data. For example, suppose we want to find all of observations in `taxrate` with a taxrate less than 6. First, let’s look at the result of just asking whether `taxrate` is less than 6:

```{code-cell} r
taxrate < 6
```

The result is a logical vector of the same length as the vector we were asking about. If we use such a vector to extract values from the `taxrate` vector, it will give us all the ones that correspond to `TRUE` values, discarding the ones that correspond to `FALSE`.

```{code-cell} r
taxrate[taxrate > 6]
```

Another important use of logical variables is counting the number of elements of a vector meet a particular condition. When a logical vector is passed to the `sum` function, `TRUE`s count as one and `FALSE`s count as 0. So we can count the number of `TRUE`s in a logical expression by passing it to `sum`:

```{code-cell} r
sum(taxrate > 6)
```

This tells us three observations in the `taxrate` vector had values greater than 6.

As another example, suppose we want to find which of the states we have information about has the highest sales tax. The `max` function will find the largest value in a vector. (Once again, note that we don’t have to worry about the size of the vector or looping over individual elements.)

```{code-cell} r
max(taxrate)
```

We can find the state which has the highest tax rate as follows:

```{code-cell} r
taxrate[taxrate == max(taxrate)]
```

Notice that we use two equal signs when testing for equality, and one equal sign when we are assigning an object to a variable.

Another useful tool for these kinds of queries is the `which` function. It converts between logical subscripts and numeric ones. For example, if we wanted to know the index of the element in the `taxrate` vector that was the biggest, we could use:

```{code-cell} r
which(taxrate == max(taxrate))
```

In fact, this is such a common operation that R provides two functions called `which.min` and `which.max` which will return the index of the minimum or maximum element of a vector:

```{code-cell} r
which.max(taxrate)
```

While it’s certainly not necessary to examine every function that we use in R, it might be interesting to see what `which.max` is doing beyond our straight-forward solution. As always, we can type the name of the function to see what it does:

```{code-cell} r
which.max
```

`.Internal` means that the function that actually finds the index of the maximum value is compiled inside of R. Generally functions like this will be faster than pure R solutions like the first one we tried. We can use the `system.time` function to see how much faster `which.max` will be. Because functions use the equal sign (`=`) to name their arguments, we’ll use the alternative assignment operator, `<-` in our call to system.time:

```r
> system.time(one <- which(taxrate == max(taxrate)))
   user  system elapsed 
      0       0       0 
```

It’s not surprising to see a time of 0 when operating on such a small vector. It doesn’t mean that it required no time to do the operation, just that the amount of time it required was smaller than the granularity of the system clock. (The granularity of the clock is simply the smallest interval of time that can be measured by the computer.) To get a good comparison, we’ll need to create a larger vector. To do this, we’ll use the `rnorm` function, which generates random numbers from the normal distribution with mean 0 and standard deviation 1. To get times that we can trust, I’ll use a vector with 10 million elements:

```r
> x = rnorm(10000000)
> system.time(one <- which(x == max(x)))
   user  system elapsed 
  0.276   0.016   0.292 
> system.time(two <- which.max(x))
   user  system elapsed 
  0.068   0.000   0.071 
```

```{code-cell} r
:tag: remove-cell
set.seed(133)
x = rnorm(10000000)
one <- which(x == max(x))
two <- which.max(x)
```

While the pure R solution seems pretty fast (0.292 seconds to find the index of the largest element in a vector of 10 million numbers), the compiled (internal) version is actually around 4 times faster!

Of course none of this matters if they don’t get the same answers:

```{code-cell} r
one
```

```{code-cell} r
two
```

The two methods do agree.

If you try this example on your own computer, you’ll see a different value for the index of the maximum. This is due to the way random numbers are generated in R, and we’ll see how to take more control of this later in the semester.

## Modes and Classes

It was mentioned earlier that all the elements of a vector must be of the same mode. To see the mode of an object, you can use the `mode` function. What happens if we try to combine objects of different modes using the `c` function? The answer is that R will find a common mode that can accomodate all the objects, resulting in the mode of some of the objects changing. For example, let’s try combining some numbers and some character strings:

```{code-cell} r
both = c('dog',3,'cat','mouse',7,12,9,'chicken')
both
```

```{code-cell} r
mode(both)
```

You can see that the numbers have been changed to characters because they are now displayed surrounded by quotes. They also will no longer behave like numbers:

```{code-cell} r
:tag: raises-exception
both[2] + both[5]
```

The error message means that the two values can no longer be added. If you really need to treat character strings like numbers, you can use the `as.numeric` function:

```{code-cell} r
as.numeric(both[2]) + as.numeric(both[5])
```

Of course, the best thing is to avoid combining objects of different modes with the `c` function. We’ll see later that R provides an object known as a list that can store different types of objects without having to change their modes.

## Reading Vectors

Once you start working with larger amounts of data, it becomes very tedious to enter data into the `c` function, especially considering the need to put quotes around character values and commas between values. To read data from a file or from the terminal without the need for quotes and commas, you can use the `scan` function. To read from a file (or a URL), pass it a quoted string with the name of the file or URL you wish to read; to read from the terminal, call scan() with no arguments, and enter a completely blank line when you’re done entering your data. Additionally, on Windows or Mac OS X, you can substitute a call to the `file.choose()` function for the quoted string with the file name, and you’ll be presented with the familiar file chooser used by most programs on those platforms.

Suppose there’s a file called `numbers` in your working directory. (You can get your working directory by calling the `getwd()` function, or set it using the `setwd` function or `File -> Change dir` selection in the R console.) Let’s say the contents of this file looks like this:

```
12 7
9 8 14 10
17
```

The `scan` function can be used to read these numbers as follows:

```{code-cell} r
nums = scan('numbers')
```

```{code-cell} r
nums
```

The optional `what=` argument to `scan` can be used to read vectors of character or logical values, but remember a vector can only hold objects all of which are of the same mode.

## Missing Values

No matter how carefully we collect our data, there will always be situations where we don’t know the value of a particular variable. For example, we might conduct a survey where we ask people 10 questions, and occasionally we forget to ask one, or people don’t know the proper answer. We don’t want values like this to enter into calculations, but we can’t just eliminate them because then observations that have missing values won’t “fit in” with the rest of the data.

In R, missing values are represented by the string `NA`. For example, suppose we have a vector of 10 values, but the fourth one is missing. I can enter a missing value by passing `NA` to the `c` function just as if it was a number (no quotes needed):

```{code-cell} r
x = c(1,4,7,NA,12,19,15,21,20)
```

R will also recognize the unquoted string `NA` as a missing value when data is read from a file or URL.

Missing values are different from other values in R in two ways:

1.  Any computation involving a missing value will return a missing value.

2.  Unlike other quantities in R, we can’t directly test to see if something is equal to a missing value with the equality operator (`==`). We must use the builtin `is.na` function, which will return `TRUE` if a value is missing and `FALSE` otherwise.

Here are some simple R statements that illustrate these points:

```{code-cell} r
x = c(1,4,7,NA,12,19,15,21,20)
mean(x)
```

```{code-cell} r
x == NA
```

Fortunately, these problems are fairly easy to solve. In the first case, many functions (like `mean`, `min`, `max`, `sd`, `quantile`, etc.) accept an `na.rm=TRUE` argument, that tells the function to remove any missing values before performing the computation:

```{code-cell} r
mean(x,na.rm=TRUE)
```

In the second case, we just need to remember to always use `is.na` whenever we are testing to see if a value is a missing value.

```{code-cell} r
is.na(x)
```

By combining a call to `is.na` to the logical “not” operator (`!`) we can filter out missing values in cases where no `na.rm=` argument is available:

```{code-cell} r
x[!is.na(x)]
```

## Matrices

A very common way of storing data is in a matrix, which is basically a two-way generalization of a vector. Instead of a single index, we can use two indexes, one representing a row and the second representing a column. The `matrix` function takes a vector and makes it into a matrix in a column-wise fashion. For example,

```{code-cell} r
mymat = matrix(1:12,4,3)
mymat
```

The last two arguments to `matrix` tell it the number of rows and columns the matrix should have. If you used a named argument, you can specify just one dimension, and R will figure out the other:

```{code-cell} r
mymat = matrix(1:12,ncol=3)
mymat
```

To create a matrix by rows instead of by columns, the `byrow=TRUE` argument can be used:

```{code-cell} r
mymat = matrix(1:12,ncol=3,byrow=TRUE)
mymat
```

When data is being read from a file, you can simply imbed a call to scan into a call to matrix. Suppose we have a file called `matrix.dat` with the following contents:

```
7 12 19 4
18 7 12 3
9 5 8 42
```

We could create a 3$\times$4 matrix, read in by rows, with the following command:

```{code-cell} r
matrix(scan('matrix.dat'),nrow=3,byrow=TRUE)
```

To access a single element of a matrix, we need to specify both the row and the column we’re interested in. Consider the following matrix, containing the numbers from 1 to 10:

```{code-cell} r
m = matrix(1:10,5,2)
m
```

Now suppose we want the element in row 4 and column 1:

```{code-cell} r
m[4,1]
```

If we leave out either one of the subscripts, we’ll get the entire row or column of the matrix, depending on which subscript we leave out:

```{code-cell} r
m[4,]
```

```{code-cell} r
m[,1]
```

## Data Frames

One shortcoming of vectors and matrices is that they can only hold one mode of data; they don’t allow us to mix, say, numbers and character strings. If we try to do so, it will change the mode of the other elements in the vector to conform. For example:

```{code-cell} r
c(12,9,"dog",7,5)
```

Notice that the numbers got changed to character values so that the vector could accomodate all the elements we passed to the `c` function. In R, a special object known as a data frame resolves this problem. A data frame is like a matrix in that it represents a rectangular array of data, but each column in a data frame can be of a different mode, allowing numbers, character strings and logical values to coincide in a single object in their original forms. Since most interesting data problems involve a mixture of character variables and numeric variables, data frames are usually the best way to store information in R. (It should be mentioned that if you’re dealing with data of a single mode, a matrix may be more efficient than a data frame.) Data frames correspond to the traditional “observations and variables” model that most statistical software uses, and they are also similar to database tables. Each row of a data frame represents an observation; the elements in a given row represent information about that observation. Each column, taken as a whole, has all the information about a particular variable for the data set.

For small datasets, you can enter each of the columns (variables) of your data frame using the `data.frame` function. For example, let’s extend our temperature example by creating a data frame that has the day of the month, the minimum temperature and the maximum temperature:

```{code-cell} r
temps = data.frame(day=1:10,
               min = c(50.7,52.8,48.6,53.0,49.9,47.9,54.1,47.6,43.6,45.5),
               max = c(59.5,55.7,57.3,71.5,69.8,68.8,67.5,66.0,66.1,61.7))
head(temps)
```

Note that the names we used when we created the data frame are displayed with the data. (You can add names after the fact with the `names` function.) Also, instead of typing the name `temps` to see the data frame, we used a call the the `head` function instead. This will show me just the first six observations (by default) of the data frame, and is very handy to check to make sure a large data.frame really looks the way you think. (There’s a function called `tail` that shows the last lines in an object as well.)

If we try to look at the class or mode of a data frame, it’s not that informative:

```{code-cell} r
class(temps)
```

```{code-cell} r
mode(temps)
```

We’ll see the same results for every data frame we use. To look at the modes of the individual columns of a data frame, we can use the `sapply` function. This function simplifies operations that would require loops in other languages, and automatically returns the appropriate results for the operation it performs. To use `sapply` on a data frame, pass the data frame as the first argument to `sapply`, and the function you wish to use as the second argument. So to find the modes of the individual columns of the `temps` data frame, we could use

```{code-cell} r
sapply(temps,mode)
```

Notice that `sapply` even labeled the result with the name of each column.

Suppose we want to concentrate on the maximum daily temperature (which we’ve called `max` in our data frame) among the days recorded. There are several ways we can refer to the columns of a data frame:

1.  Probably the easiest way to refer to this column is to use a special notation that eliminates the need to put quotes around the variable names (unless they contain blanks or other special characters). Separate the data frame name from the variable name with a dollar sign (`$`):

    ```{code-cell} r
    temps$max
    ```

2.  We can treat the data frame like it was a matrix. Since the maximum temperature is in the third column, we could say

    ```{code-cell} r
    temps[,3]
    ```

3.  Since we named the columns of `temps` we can use a character subscript:

    ```{code-cell} r
    temps[,"max"]
    ```

4.  When you use a single subscript with a data frame, it refers to a data frame consisting of just that column. R also provides a special subscripting method (double brackets) to extract the actual data (in this case a vector) from the data frame:

    ```{code-cell} r
    temps['max']
    ```

    ```{code-cell} r
    temps[['max']]
    ```

    Notice that this second form is identical to `temps$max`. We could also use the equivalent numerical subscript (in this case 3) with single or double brackets.

## More on Data Frames

1.  Notice that if you want to extract more than one column of a data frame, you need to use single brackets, not double:

    ```{code-cell} r
    temps[c('min','max')]
    ```

    ```{code-cell} r
    :tag: raises-exception
    temps[[c('min','max')]]
    ```

2.  If you want to work with a data frame without having to constantly retype the data frame’s name, you can use the `with` function. Suppose we want to convert our minimum and maximum temperatures to centigrade, and then calculate the difference between them. Using `with`, we can write:

    ```{code-cell} r
    with(temps,5/9*(max-32) - 5/9*(min-32))
    ```

    which may be more convenient than typing out the data frame name repeatedly:

    ```{code-cell} r
    5/9*(temps$max-32) - 5/9*(temps$min-32)
    ```

3.  Finally, if the goal is to a add one or more new columns to a data frame, you can combine a few operations into one using the `transform` function. The first argument to `transform` is the name of the data frame that will be used to construct the new columns. The remaining arguments to `transform` are name/value pairs describing the new columns. For example, suppose we wanted to create a new variable in the `temps` data frame called `range`, representing the difference between the `min` and `max` values for each day. We could use `transform` as follows:

    ```{code-cell} r
    temps = transform(temps,range = max - min)
    head(temps)
    ```

    As can be seen, `transform` returns a new data frame like the original one, but with one or more new columns added.

## Reading Data Frames from Files and URLs

While creating a data frame the way we just did is very handy for quick examples, it’s actually pretty rare to enter a data frame in that way; usually we’ll be reading data from a file or possibly a URL. In these cases, the `read.table` function (or one of its’ closely related variations described below) can be used. `read.table` tries to be clever about figuring out what type of data you’ll be using, and automatically determines how each column of the data frame should be stored. One problem with this scheme is has to do with a special type of variable known as a factor. A factor in R is a variable that is stored as an integer, but displayed as a character string. By default, `read.table` will automatically turn all the character variables that it reads into factors. You can recognize factors by using either the `is.factor` function or by examining the object’s class, using the `class` function. Factors are very useful for storing large data sets compactly, as well as for statistical modeling and other tasks, but when you’re first working with R they’ll most likely just get in the way. To avoid `read.table` from doing any factor conversions, pass the `stringsAsFactors=FALSE` argument as shown in the examples below.

:::{note} Editor's note
Since R 4.0.0 (2020), `read.table` and its variants no longer do this: `stringsAsFactors` is `FALSE` by default. Character variables stay character unless you pass `stringsAsFactors=TRUE`.
:::

By default, R expects there to be at least one space or tab between each of the data values in your input file; if you’re using a different character to separate your values, you can specify it with the `sep=` argument. Two special versions of `read.table` are provided to handle two common cases: `read.csv` for files where the data is separated by commas, and `read.delim` when a tab character is used to separate values. On the other hand, if the variables in your input data occupy the same columns for every line in the file, the `read.fwf` can be used to turn your data into a data frame.

If the first line of your input file contains the names of the variables in your data separated with the same separator used for the rest of the data, you can pass the `header=TRUE` argument to `read.table` and its variants, and the variables (columns) of your data frame will be named accordingly. Otherwise, names like `V1`, `V2`, etc. will be used.

As an example of how to read data into a data frame, the URL\
<http://www.stat.berkeley.edu/classes/s133/data/world.txt> contains information about literacy, gross domestic product, income and military expenditures for about 150 countries. Here are the first few lines of the file:

```
country,gdp,income,literacy,military
Albania,4500,4937,98.7,56500000
Algeria,5900,6799,69.8,2.48e+09
Angola,1900,2457,66.8,183580000
Argentina,11200,12468,97.2,4.3e+09
Armenia,3900,3806,99.4,1.35e+08
```

(You can use your favorite browser to examine a file like this, or you can use R’s `download.file` and `file.edit` functions to download a copy to your computer and examine it locally.)

Since the values are separated by commas, and the variable names can be found in the first line of the file, we can read the data into a data frame as follows:

```{code-cell} r
world = read.csv('world.txt',header=TRUE,stringsAsFactors=FALSE)
```

Now that we’ve created the data frame, we need to look at some ways to understand what our data is like. The class and mode of objects in R is very important, but if we query them for our data frame, they’re not very interesting:

```{code-cell} r
mode(world)
```

```{code-cell} r
class(world)
```

Note that a data frame is also a list. We’ll look at lists in more detail later. As we’ve seen, we can use the `sapply` function to see the modes of the individual columns. This function will apply a function to each element of a list; for a data frame these elements represent the columns (variables), so it will do exactly what we want:

```{code-cell} r
sapply(world,mode)
```

```{code-cell} r
sapply(world,class)
```

You might want to experiment with `sapply` using other functions to get familiar with some strategies for dealing with data frames.

You can always view the names of the variables in a data frame by using the `names` function, and the size (number of observations and number of variables) using the `dim` function:

```{code-cell} r
names(world)
```

```{code-cell} r
dim(world)
```

Suppose we want to see the country for which military spending is the highest. We can use the `which.max` function that we used before but extra care is needed to make sure we get the piece of the data frame we want. Since each country occupies one row in the data frame, we want all of the columns in that row, and we can leave the second index of the data frame blank:

```{code-cell} r
world[which.max(world$military),]
```

The `142` at the beginning of the line is the row number of the observation. If you’d like to use a more informative label for the rows, look at the `row.names=` argument in `read.table` and `data.frame`, or use the assignment form of the `row.names` function if the data frame already exists.

:::{note} Editor's note
With the copy of `world.txt` used to build this page, the row number is 141.
:::

These types of queries, where we want to find observations from a data frame that have certain properties, are so common that R provides a function called `subset` to make them easier and more readable. The `subset` function requires two arguments: the first is a data frame, and the second is the condition that you want to use to create the subset. An optional third argument called `select=` allows you to specify which of the variables in the data frame you’re interested in. The return value from `subset` is a data frame, so you can use it anywhere that you’d normally use a data frame. A very attractive feature of subset is that you can refer to the columns of a data frame directly in the second or third arguments; you don’t need to keep retyping the data frame’s name, or surround all the variable names with quotes. Suppose we want to find those countries whose literacy rate is below 20%. We could use the `subset` function like this:

```{code-cell} r
subset(world,literacy < 20)
```

One other nice feature of the `select=` argument is that it converts variable names to numbers before extracting the requested variables, so you can use “ranges” of variable names to specify contiguous columns in a data frame. For example, here are the names for the `world` data frame:

```{code-cell} r
names(world)
```

To create a data frame with just the last three variables, we could use

```{code-cell} r
:tag: remove-output
subset(world,select=income:military)
```

If we were interested in a particular variable, it would be useful to reorder the rows of our data frame so that they were arranged in descending or ascending order of that variable. It’s easy enough to sort a variable in R; using `literacy` as an example, we simply call the `sort` routine:

```{code-cell} r
sort(world$literacy)
```

To reorder the rows of a data frame to correspond to the sorted order of one of the variables in the data frame, the `order` function can be used. This function returns a set of indices which are in the proper order to rearrange the data frame appropriately. (Perhaps the easiest way to understand what the `order` function is to realize that `x[order(x)]` is the same as `sort(x)`.)

```{code-cell} r
sworld = world[order(world$literacy),]
head(sworld)
```

To sort by descending values of a variable, pass the `decreasing=TRUE` argument to `sort` or `order`.

When you’re first working with a data frame, it can be helpful to get some preliminary information about the variables. One easy way to do this is to pass the data frame to the `summary` function, which understands what a data frame is, and will give separate summaries for each of the variables:

```{code-cell} r
summary(world)
```

Another useful way to view the properties of a variable is with the `stem` function, which produces a text-base stem-and-leaf diagram. Each observation for the variable is represented by a number in the diagram showing that observation’s value:

```{code-cell} r
stem(world$gdp)
```

Graphical techniques are often useful when exploring a data frame. While we’ll look at graphics in more detail later, the functions `boxplot`, `hist`, and `plot` combined with the `density` function are often good choices. Here are examples:

```{code-cell} r
boxplot(world$gdp,main='Boxplot of GDP')
hist(world$gdp,main='Histogram of GDP')
plot(density(world$gdp),main='Density of GDP')
```

## Working with Multiple Data Frames

Suppose we want to add some additional information to our data frame, for example the continents in which the countries can be found. Very often we have information from different sources and it’s very important to combine it correctly. The URL\
<http://www.stat.berkeley.edu/s133/data/conts.txt> contains the information about the continents. Here are the first few lines of that file:

```
country,cont
Afghanistan,AS
Albania,EU
Algeria,AF
American Samoa,OC
Andorra,EU
```

In R, the `merge` function allows you to combine two data frames based on the value of a variable that’s common to both of them. The new data frame will have all of the variables from both of the original data frames. First, we’ll read in the continent values into a data frame called `conts`:

```{code-cell} r
conts = read.csv('conts.txt',na.string='.',stringsAsFactors=FALSE)
```

To merge two data frames, we simply need to tell the `merge` function which variable(s) the two data frames have in common, in this case `country`:

```{code-cell} r
world1 = merge(world,conts,by='country')
```

Notice that we pass the name of the variable that we want to merge by, not the actual value of the variable itself. The first few records of the merged data set look like this:

```{code-cell} r
head(world1)
```

We’ve already seen how to count specific conditions, like how many countries in our data frame are in Europe:

```{code-cell} r
sum(world1$cont == 'EU')
```

It would be tedious to have to repeat this for each of the continents. Instead, we can use the `table` function:

```{code-cell} r
table(world1$cont)
```

We can now examine the variables taking into account the continent that they’re in. For example, suppose we wanted to view the literacy rates of countries in the different continents. We can produce side-by-side boxplots like this:

```{code-cell} r
:label: cont-lit
:class: plot-below
boxplot(split(world1$literacy,world1$cont),main='Literacy by Continent')
```

![](#cont-lit)

Now let’s concentrate on plots involving two variables. It may be surprising, but R is smart enough to know how to “plot” a dataframe. It actually calls the `pairs` function, which will produce what’s called a scatterplot matrix. This is a display with many little graphs showing the relationships between each pair of variables in the data frame. Before we can call `plot`, we need to remove the character variables (`country` and `cont`) from the data using negative subscripts:

```{code-cell} r
:label: plotworld
:class: plot-below
plot(world1[,-c(1,6)])
```

The resulting plot looks like this:

![](#plotworld)

As we’d expect, `gdp` (Gross Domestic Product) and `income` seem to have a very consistent relationship. The relation between `literacy` and `income` appears to be interesting, so we’ll examine it in more detail, by making a separate plot for it:

```{code-cell} r
:label: litinc
:class: plot-below
with(world,plot(literacy,income))
```

The first variable we pass to plot (`literacy` in this example) will be used for the x-axis, and the second (`income`) will be used on the y-axis. The plot looks like this:

![](#litinc)

In many cases, the most interesting points on a graph are the ones that don’t follow the usual relationships. In this case, there are a few points where the income is a bit higher than we’d expect based on the other countries, considering the rate of literacy. To see which countries they represent, we can use the `identify` function. You call `identify` with the same arguments as you passed to `plot`; then when you click on a point on the graph with the left mouse button, its row number will be printed on the graph. It’s usually helpful to have more than just the row number, so identify is usually called with a `labels=` argument. In this case, the obvious choice is the country name. The way to stop identifying points depends on your operating system; on Windows, right click on the plot and choose “Stop”; on Unix/Linux click on the plot window with the middle button. Here’s the previous graph after some of the outlier points are identified:

![](images/litinc-i.png)

## Adding Color to Plots

Color is often refered to as the third dimension of a 2-dimensional plot, because it allows us to add extra information to an ordinary scatterplot. Consider the graph of literacy and income. By examining boxplots, we can see that there are differences among the distributions of income (and literacy) for the different continents, and it would be nice to display some of that information on a scatterplot. This is one situation where factors come in very handy. Since factors are stored internally as numbers (starting at 1 and going up to the number of unique levels of the factor), it’s very easy to assign different observations different colors based on the value of a factor variable.

To illustrate, let’s replot the income vs. literacy graph, but this time we’ll convert the continent into a factor and use it to decide on the color of the points that will be used for each country. First, consider the `world1` data frame. In that data frame, the continent is stored in the column (variable) called `cont`. We convert this variable to a factor with the `factor` function. First, let’s look at the mode and class of the variable before we convert it to a factor:

```{code-cell} r
mode(world1$cont)
```

```{code-cell} r
class(world1$cont)
```

```{code-cell} r
world1$cont = factor(world1$cont)
```

In many situations, the `cont` variable will behave the same as it did when it was a simple character variable, but notice that its mode and class have changed:

```{code-cell} r
mode(world1$cont)
```

```{code-cell} r
class(world1$cont)
```

Having made `cont` into a factor, we need to choose some colors to represent the different continents. There are a few ways to tell R what colors you want to use. The easiest is to just use a color’s name. Most colors you think of will work, but you can run the `colors` function without an argument to see the official list. You can also use the method that’s commonly use by web designers, where colors are specified as a pound sign (`#`) followed by 3 sets of hexadecimal digits providing the levels of red, green and blue, respectively. Using this scheme, red is represented as ’#FF0000’, green as ’#00FF00’, and blue as ’#0000FF’. To see how many unique values of `cont` there are, we can use the `levels` function, since it’s a factor. (For non-factors, the `unique` function is available, but it may give the levels in an unexpected order.)

```{code-cell} r
levels(world1$cont)
```

There are six levels. The first step is to create a vector of color values:

```{code-cell} r
mycolors = c('red','yellow','blue','green','orange','violet')
```

To make the best possible graph, you should probably be more careful when choosing the colors, but this will serve as a simple example.

Now, when we make the scatterplot, we add an additional argument, `col=`, which is a vector of the same length as the number of pairs of points that we’re plotting – the color in each position corresponds to the color that will be used to draw that point on the graph. Probably the easiest way to do that is to use the value of the factor `cont` as a subscript to the `mycolors` vector that we created earlier. (If you don’t see why this does what we want, please take a look at the result of `mycolors[world1$cont]`).

```{code-cell} r
with(world1,plot(literacy,income,col=mycolors[cont]))
```

There’s one more detail that we need to take care of. Since we’re using color on the graph, we have to provide some way that someone viewing the graph can tell which color represents which continent, i.e. we need to add a legend to the graph. In R, this is done with the `legend` command. There are many options to this command, but in it’s simplest form we just tell R where to put the legend, whether we should show points or lines, and what colors they should be. A title for the legend can also be added, which is a good idea in this example, because the meaning of the continent abbreviations may not be immediately apparent. You can specify x- and y-coordinates for the legend location or you can use one of several shortcuts like "topleft" to do things automatically. (You may also want to look at the `locator` command, that lets you decide where to place your legends interactively). For our example, the following will place a legend in an appropriate place; the `title` command is also used to add a title to the plot:

```{code-cell} r
:label: litinc-color
:class: plot-below
with(world1,plot(literacy,income,col=mycolors[cont]))
with(world1,legend('topleft',legend=levels(cont),col=mycolors,pch=1,title='Continent'))
title('Income versus Literacy for Countries around the World')
```

Notice how the `title` function can be used to add a title to a plot after it’s displayed if you forget to provide a `main=` argument to `plot`.

The `pch=` argument to the `legend` function is a graphics parameter representing the *p*lotting *ch*aracter. While the `plot` function uses a value of `pch=1` by default, the `legend` function won’t display anything if you don’t provide a `pch=` argument. (You might want to experiment with different values for the `pch=` argument in the `plot` function.) Here’s what the plot looks like:

![](#litinc-color)

## Using Dates in R

Dates on computers have been the source of much anxiety, especially at the turn of the century, when people felt that many computers wouldn’t understand the new millenium. These fears were based on the fact that certain programs would store the value of the year in just 2 digits, causing great confusion when the century “turned over”. In R, dates are stored as they have traditionally been stored on Unix computers – as the number of days from a reference date, in this case January 1, 1970, with earlier days being represented by negative numbers. When dates are stored this way, they can be manipulated like any other numeric variable (as far as it makes sense). In particular, you can compare or sort dates, take the difference between two dates, or add an increment of days, weeks, months or years to a date. The class of such dates is `Date` and their mode is numeric. Dates are created with `as.Date`, and formatted for printing with `format` (which will recognize dates and do the right thing.)

Because dates can be written in so many different formats, R uses a standard way of providing flexibility when reading or displaying dates. A set of format codes, some of which are shown in the table below, is used to describe what the input or output form of the date looks like. The default format for `as.Date` is a four digit year, followed by a month, then a day, separated by either dashes or slashes. So conversions like this happen automatically:

```{code-cell} r
as.Date('1915-6-16')
```

```{code-cell} r
as.Date('1890/2/17')
```

The formatting codes are as follows:

| Code | Value                             |
|:-----|:----------------------------------|
| `%d` | Day of the month (decimal number) |
| `%m` | Month (decimal number)            |
| `%b` | Month (abbreviated)               |
| `%B` | Month (full name)                 |
| `%y` | Year (2 digit)                    |
| `%Y` | Year (4 digit)                    |

(For a complete list of the format codes, see the R help page for the `strptime` function.)

As an example of reading dates, the URL <http://www.stat.berkeley.edu/classes/s133/data/movies.txt> contains the names, release dates, and box office earnings for around 700 of the most popular movies of all time. The first few lines of the input file look like this:

:::{note} Editor's note
The copy of `movies.txt` used to build this page contains 1000 movies.
:::

```
Rank|name|box|date
1|Avatar|$759.563|December 18, 2009
2|Titanic|$600.788|December 19, 1997
3|The Dark Knight|$533.184|July 18, 2008
```

As can be seen, the fields are separated by vertical bars, so we can use `read.delim` with the appropriate `sep=` argument.

```{code-cell} r
movies = read.delim('movies.txt',
sep='|',stringsAsFactors=FALSE)
head(movies)
```

The first step in using a data frame is making sure that we know what we’re dealing with. A good first step is to use the `sapply` function to look at the mode of each of the variables:

```{code-cell} r
sapply(movies,mode)
```

Unfortunately, the box office receipts (`box`) are character, not numeric. That’s because R doesn’t recognize a dollar sign (`$`) as being part of a number. (R has the same problem with commas.) We can remove the dollar sign with the `sub` function, and then use `as.numeric` to make the result into a number:

```{code-cell} r
movies$box = as.numeric(sub('\\$','',movies$box))
```

To convert the character `date` values to R `Date` objects, we can use `as.Date` with the appropriate format: in this case it’s the month name followed by the day of the month, a comma and the four digit year. Consulting the table of format codes, this translates to `'%B %d, %Y'`:

```{code-cell} r
movies$date = as.Date(movies$date,'%B %d, %Y')
head(movies$date)
```

The format that R now uses to print the dates is the standard `Date` format, letting us know that we’ve done the conversion correctly. (If we wanted to recover the original format, we could use the `format` function with a format similar to the one we used to read the data.)

Now we can perform calculations using the date. For example, to see the difference in time between the release of Titanic and Avatar (2 very popular movies directed by James Cameron), we could use:

```{code-cell} r
movies$date[movies$name == 'Avatar'] - movies$date[movies$name == 'Titanic']
```

Even though the result prints out as a character string, it’s actually just a number which can be used any way a number could be used.

Now suppose we want to see the time difference in years. To convert days to years, we can divide by 365.25. (The .25 tries to account for leap years.):

```{code-cell} r
diff = movies$date[movies$name == 'Avatar'] - movies$date[movies$name == 'Titanic']
diff / 365.25
```

We could either adjust the `units` attribute of this value or use `as.numeric` to convert it to an ordinary number. (In R, an attribute is additional information stored along with a variable.)

```{code-cell} r
diff = diff / 365.25
attr(diff,'units') = 'years'
diff
```

```{code-cell} r
as.numeric(diff)
```

Either way, it will be treated as an ordinary number when used in a calculation.

The `Sys.Date` function can be used to return the current date, so R can calculate the time until any date you choose. For example, the midterm for this class is March 2, 2011:

```r
> as.Date('2011-03-02') - Sys.Date()
Time difference of 28 days
```

Another way to create dates is with the `ISOdate` function. This function accepts three numbers representing the year, month and day of the date that is desired. So to reproduce the midterm date we could use

```{code-cell} r
midterm = ISOdate(2011,3,2)
midterm
```

Notice that, along with the date, a time is printed. That’s because `ISOdate` returns an object of class `POSIXt`, not `Date`. To make a date like this work properly with objects of class `Date`, you can use the `as.Date` function.

Once we’ve created an R `Date` value, we can use the functions `months`, `weekdays` or `quarters` to extract those parts of the date. For example, to see which day of the week these very popular movies were released, we could use the `table` function combined with `weekdays`:

```{code-cell} r
table(weekdays(movies$date))
```

Notice that the ordering of the days is not what we’d normally expect. This problem can be solved by creating a factor that has the levels in the correct order:

```{code-cell} r
movies$weekday = factor(weekdays(movies$date),
   levels = c('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'))
```

Now we can use `weekday` to get a nicer table:

```{code-cell} r
table(movies$weekday)
```

Similarly, if we wanted to graphically display a chart showing which month of the year the popular movies were released in, we could first create an ordered factor, then use the `barplot` function:

```{code-cell} r
:label: months
:class: plot-below
movies$month = factor(months(movies$date),levels=c('January','February','March','April','May','June','July','August','September','October','November','December'))
barplot(table(movies$month),main='Release Month for Top 1000 Movies')
```

![](#months)

To do a similar thing with years, we’d have to create a new variable that represented the year using the `format` function. For a four digit year the format code is `%Y`, so we could make a table of the hit movies by year like this:

```{code-cell} r
table(format(movies$date,'%Y'))
```

## Data Summaries

We’ve looked at a few graphical techniques for exploring data, and now we’re going to turn to a numerical one. Consider the question ”Which day of the week has the highest average box office for hit movies released on that day?”. As a first step in answering that question, it would be helpful to look at the mean box office receipts for each of the days. If you look for a function to do that specific task, you probably wouldn’t find one, because R takes the more general approach of providing a function that will allow you to calculate anything you want from vectors of values broken down by groups. In fact, there are a variety of ways to do this. The one we’re going to look at is called `aggregate`. You pass `aggregate` a vector or data frame containing the variables you want to summarize, a list of the groups to summarize by, and the function you’d like to use for your summaries. That way, a single function can perform many tasks, and, as we’ll see when we learn to write functions, it even allows R to do things that the developers of R never imagined. For now, we’ll stick to some built in functions, like `mean`. To find the means for the box office receipts for each day of the week, we could use a call to aggregate like this:

```{code-cell} r
aggregate(movies$box,movies['weekday'],mean)
```

The same thing could be done to calculate other statistics, like `median`, `min`, `max`, or any statistic that returns a single scalar value for each group. Another nice feature of `aggregate` is that it if the first argument is a data frame, it will calculate the statistic for each column of the data frame. If we passed `aggregate` both the `rank` and `box`, we’d get two columns of summaries:

```{code-cell} r
aggregate(movies[,c('rank','box')],movies['weekday'],mean)
```

To add a column of counts to the table, we can create a data frame from the `table` function, and merge it with the aggregated results:

```{code-cell} r
dat =  aggregate(movies[,c('rank','box')],movies['weekday'],mean)
cts = as.data.frame(table(movies$weekday))
head(cts)
```

To make the merge simpler, we rename the first column of `cts` to `weekday`.

```{code-cell} r
names(cts)[1] = 'weekday'
res = merge(cts,dat)
head(res)
```

Notice that the default behaviour of `merge` is to sort the columns before merging, so that we’ve lost the order that the `levels=` argument prescribed. The `sort=FALSE` argument to `merge` can be used to prevent that:

```{code-cell} r
res = merge(cts,dat,sort=FALSE)
head(res)
```

## Functions

As you’ve already noticed, functions play an important role in R. A very attractive feature of R is that you can write your own functions which work exactly the same as the ones that are part of the official R release. In fact, if you create a function with the same name as one that’s already part of R, it will override the built-in function, and possibly cause problems. For that reason, it’s a good idea to make sure that there’s not already another function with the name you want to use. If you type the name you’re thinking of, and R responds with a message like “`object "xyz"` not found” you’re probably safe.

There are several reasons why creating your own functions is a good idea.

1.  If you find yourself writing the same code over and over again as you work on different problems, you can write a function that incorporates whatever it is you’re doing and call the function, instead of rewriting the code over and over.

2.  All of the functions you create are saved in your workspace along with your data. So if you put the bulk of your work into functions that you create, R will automatically save them for you (if you tell R to save your workspace when your quit.)

3.  It’s very easy to write “wrappers” around existing functions to make a custom version that sets the arguments to another function to be just what you want. R provides a special mechanism to “pass along” any extra arguments the other function might need.

4.  You can pass your own functions to built-in R functions like `aggregate`, `by`, `apply`, `sapply`, `lapply`, `mapply`, `sweep` and other functions to efficiently and easy perform customized tasks.

Before getting down to the details of writing your own functions, it’s a good idea to understand how functions in R work. Every function in R has a set of arguments that it accepts. You can see the arguments that built-in functions take in a number of ways: viewing the help page, typing the name of the function in the interpreter, or using the `args` function. When you call a function, you can simply pass it arguments, in which case they must line up exactly with the way the function is designed, or you can specifically pass particular arguments in whatever order you like by providing the with names using the `name=value` syntax. You also can combine the two, passing unnamed arguments (which have to match the function’s definition exactly), followed by named arguments in whatever order you like. For example, consider the function `read.table`. We can view its argument list with the command:

```{code-cell} r
args(read.table)
```

This argument list tells us that, if we pass unnamed arguments to `read.table`, it will interpret the first as `file`, the next as `header`, then `sep`, and so on. Thus if we wanted to read the file `my.data`, with `header` set to `TRUE` and `sep` set to `','`, any of the following calls would be equivalent:

```r
read.table('my.data',TRUE,',')
read.table(sep=',',TRUE,file='my.data')
read.table(file='my.data',sep=',',header=TRUE)
read.table('my.data',sep=',',header=TRUE)
```

Notice that all of the arguments in the argument list for `read.table` have values after the name of the argument, except for the `file` argument. This means that `file` is the only required argument to `read.table`; any of the other arguments are optional, and if we don’t specify them the default values that appear in the argument list will be used. Most R functions are written so the the first few arguments will be the ones that will usually be used so that their values can be entered without providing names, with the other arguments being optional. Optional arguments can be passed to a function by position, but are much more commonly passed using the `name=value` syntax, as in the last example of calling `read.table`.

Now let’s take a look at the function `read.csv`. You may recall that this function simply calls `read.table` with a set of parameters that makes sense for reading comma separated files. Here’s `read.csv`’s function definition, produced by simply typing the function’s name at the R prompt:

```r
function (file, header = TRUE, sep = ",", quote = "\"", dec = ".",
    fill = TRUE, comment.char = "", ...)
read.table(file = file, header = header, sep = sep, quote = quote,
    dec = dec, fill = fill, comment.char = comment.char, ...)
<environment: namespace:utils>
```

Pay special attention to the three periods (`...`) in the argument list. Notice that they also appear in the call to `read.table` inside the function’s body. The three dots mean all the arguments that were passed to the function that didn’t match any of the previous arguments in the argument list. So if you pass anything other than `file`, `header`, `sep`, `quote`, `dec`, or `fill` to `read.csv`, it will be part of the three dots; by putting the three dots at the end of the argument list in the call to `read.table`, all those unmatched arguments are simply passed along to `read.table`. So if you make a call to `read.csv` like this:

```r
read.csv(filename,stringsAsFactors=FALSE)
```

the `stringsAsFactors=FALSE` will get passed to `read.table`, even though it wasn’t explicitly named in the argument list. Without the three dots, R will not accept any arguments that aren’t explicitly named in the argument list of the function definition. If you want to intercept the extra arguments yourself, you can include the three dots at the end of the argument list when you define your function, and create a list of those arguments inside the function body by refering to `list(...)`.

Suppose you want to create a function that will call `read.csv` with a filename, but which will automatically set the `stringsAsFactors=FALSE` parameter. For maximum flexibility, we’d want to be able to pass other arguments (like `na.strings=`, or `quote=`) to `read.csv`, so we’ll include the three dots at the end of the argument list. We could name the function `read.csv` and overwrite the built-in version, but that’s not a good idea, if for no other reason than the confusion it would cause if someone else tried to understand your programs! Suppose we call the function `myread.csv`. We could write a function definition as follows:

```{code-cell} r
myread.csv = function(file,stringsAsFactors=FALSE,...){
   read.csv(file,stringsAsFactors=stringsAsFactors,...)
}
```

Now, we could simply use

```r
thedata = myread.csv(filename)
```

to read a comma-separated file with `stringsAsFactors=FALSE`. You could still pass any of `read.table`’s arguments to the function (including `stringsAsFactors=TRUE` if you wanted), and, if you ask R to save your workspace when you quit, the function will be available to you next time you start R in the same directory.

## Functions

When you create a function, it defines a separate environment and the variables you create inside your function only exist in that function environment; when you return to where you called the function from, those variables no longer exist. You can refer to other objects that are in the calling environment, but if you make any changes to them, the changes will only take place in the function environment. To get information back to the calling environment, you must pass a return value, which will be available through the functions name. R will automatically return the last unassigned value it encounters in your function, or you can place the object you want to return in a call to the `return` function. You can only return a single object from a function in R; if you need to return multiple objects, you need to return a list containing those objects, and extract them from the list when you return to the calling environment.

As a simple example of a function that returns a value, suppose we want to calculate the ratio of the maximum value of a vector to the minimum value of the vector. Here’s a function definition that will do the job:

```{code-cell} r
maxminratio = function(x)max(x)/min(x)
```

Notice for a single line function you don’t need to use brackets (`{}`) around the function body, but you are free to do so if you like. Since the final statement wasn’t assigned to a variable, it will be used as a return value when the function is called. Alternatively, the value could be placed in a call to the `return` function. If we wanted to find the max to min ratio for all the columns of the matrix, we could use our function with the `apply` function:

```{code-cell} r
apply(mymat,2,maxminratio)
```

The `2` in the call to apply tells it to operate on the columns of the matrix; a `1` would be used to work on the rows.

Before we leave this example, it should be pointed out that this function has a weakness – what if we pass it a vector that has missing values? Since we’re calling `min` and `max` without the `na.rm=TRUE` argument, we’ll always get a missing value if our input data has any missing values. One way to solve the problem is to just put the `na.rm=TRUE` argument into the calls to `min` and `max`. A better way would be to create a new argument with a default value. That way, we still only have to pass one argument to our function, but we can modify the `na.rm=` argument if we need to.

```{code-cell} r
maxminratio = function(x,na.rm=TRUE)max(x,na.rm=na.rm)/min(x,na.rm=na.rm)
```

If you look at the function definitions for functions in R, you’ll see that many of them use this method of setting defaults in the argument list.

As your functions get longer and more complex, it becomes more difficult to simply type them into an interactive R session. To make it easy to edit functions, R provides the `edit` command, which will open an editor appropriate to your operating system. When you close the editor, the `edit` function will return the edited copy of your function, so it’s important to remember to assign the return value from `edit` to the function’s name. If you’ve already defined a function, you can edit it by simply passing it to `edit`, as in

```r
minmaxratio = edit(minmaxratio)
```

You may also want to consider the `fix` function, which automates the process slightly.

To start from scratch, you can use a call to `edit` like this:

```r
newfunction = edit(function(){})
```

Suppose we want to write a function that will allow us to calculate the mean of all the appropriate columns of a data frame, broken down by a grouping variable, and and including the counts for the grouping variables in the output. When you’re working on developing a function, it’s usually easier to solve the problem with a sample data set, and then generalize it to a function. We’ll use the `movies` data frame as an example, with both `weekday` and `month` as potential grouping variables. First, let’s go over the steps to create the `movies` data frame with both grouping variables:

```{code-cell} r
movies = read.delim('movies.txt',
sep='|',stringsAsFactors=FALSE)
movies$box = as.numeric(sub('\\$','',movies$box))
movies$date = as.Date(movies$date,'%B %d, %Y')
movies$weekday = weekdays(movies$date)
movies$weekday = factor(weekdays(movies$date),
   levels = c('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday'))
movies$month = months(movies$date)
movies$month = factor(months(movies$date),levels=c('January','February','March',
 'April','May','June','July','August','September','October','November','December'))
```

Since I’ve done a fair amount of processing to this data set, and since I’m going to want to use it later for testing my function, I’m going to use the `save` function to write a copy of the data frame to a file. This function writes out R objects in R’s internal format, just like the workspace is saved at the end of an R session. You can also transfer a file produced by `save` to a different computer, because R uses the same format for its saved objects on all operating systems. Since `save` accepts a variable number of arguments, we need to specify the `file=` argument when we call it:

```{code-cell} r
save(movies,file='movies.rda')
```

You can use whatever extension you want, but `.rda` or `.Rdata` are common choices.

It’s often useful to breakdown the steps of a problem like this, and solve each one before going on to the next. Here are the steps we’ll need to go through to create our function.

1.  Find the appropriate columns of the data frame for the aggregate function.

2.  Write the call to the `aggregate` function that will give us the mean for each group.

3.  Write the call to the `function` to get the counts and convert it to a data frame.

4.  Merge together the results from `aggregate` and `table` to give us our result.

To find the appropriate variables, we can examine the `class` and `mode` of each column of our data frame:

```{code-cell} r
sapply(movies,class)
```

```{code-cell} r
sapply(movies,mode)
```

For this data frame, the appropriate variables for aggregation would be `rank` and `box`, so we have to come up with some logic that would select only those columns. One easy way is to select those columns whose class is either `numeric` or `integer`. We can use the `|` operator which represents a logical “or” to create a logical vector that will let us select the columns we want. (There’s also the `&` operator which is used to test for a logical “and”.)

```{code-cell} r
classes = sapply(movies,class)
numcols = classes == 'integer' | classes == 'numeric'
```

While this will certainly work, R provides an operator that makes expressions like this easier to write. The `%in%` operator allows us to test for equality to more than one value at a time, without having to do multiple tests. In this example we can use it as follows:

```{code-cell} r
numcols = sapply(movies,class) %in% c('integer','numeric')
```

Now we need to write a call to the `aggregate` function that will find the means for each variable based on a grouping variable. To develop the appropriate call, we’ll use `weekday` as a grouping variable:

```{code-cell} r
result = aggregate(movies[,numcols],movies['weekday'],mean)
result
```

Similarly, we need to create a data frame of counts that can be merged with the result of `aggregate`:

```{code-cell} r
counts = as.data.frame(table(movies['weekday']))
counts
```

Unfortunately, this doesn’t name the first column appropriately for the `merge` function. The best way to solve this problem is to change the name of the first column of the `counts` data frame to the name of the grouping variable. Recall that using the `sort=FALSE` argument to `merge` will retain the order of the grouping variable that we specified with the `levels=` argument to `factor`

:::{note} Editor's note
Current versions of R do name this column `weekday`, as the output above shows. When this was written, the name was `Var1`. The renaming step below is harmless.
:::

```{code-cell} r
names(counts)[1] = 'weekday'
merge(counts,result,sort=FALSE)
```

This gives us exactly the result we want, with the columns labeled appropriately.

To convert this to a function, let’s put together all the steps we just performed:

```{code-cell} r
load('movies.rda')
numcols = sapply(movies,class) %in% c('integer','numeric')
result = aggregate(movies[,numcols],movies['weekday'],mean)
counts = as.data.frame(table(movies['weekday']))
names(counts)[1] = 'weekday'
merge(counts,result,sort=FALSE)
```

To convert these steps into a function that we could use with any data frame, we need to identify the parts of these statements that would change with different data. In this case, there are two variables that we’d have to change: `movies` which represents the data frame we’re using, and `'weekday'` which represents the grouping variable we’re using. Here’s a function that will perform these operations for any combination of data frame and grouping variable. (I’ll change `movies` to `df` and `'weekday'` to `grp` to make the names more general, and name the function `aggall`:

```{code-cell} r
aggall = function(df,grp){
   numcols = sapply(df,class) %in% c('integer','numeric')
   result = aggregate(df[,numcols],df[grp],mean)
   counts = as.data.frame(table(df[grp]))
   names(counts)[1] = grp
   merge(counts,result,sort=FALSE)
}
```

I’m taking advantage of the fact the R functions will return the result of the last statement in the function that’s not assigned to a variable, which in this case is the result of the `merge` function. Alternatively, I could assign the result of the merge function to a variable and use the `return` function to pass back the result. At this point it would be a good idea to copy our function into a text file so that we can re-enter it into our R session whenever we need it. You could copy the definition from the console, and remove the `>` prompts, or you could use the `history` command to cut and paste the function without the prompts. (Other ways of saving the text of the function include the `dput` and `dump` functions, or simply making sure you save the workspace before quitting R.) I’ll call the text file that I paste the definition into `aggall.r`.

Now that we have the function written, we need to test it. It’s often a good idea to test your functions in a “fresh” R session. We can get the `movies` data frame back into our workspace by using the `load` command, passing it the name of the file that we created earlier with the `save` command, and we can use the `source` function to read back the definition of the `aggall` function:

```{code-cell} r
rm(list=objects())  # removes everything from your workspace !!
source('aggall.r')
load('movies.rda')
```

The first test would be to use the `movies` data frame, but with a different grouping variable:

```{code-cell} r
aggall(movies,'month')
```

It seems to work well.

But the real test is to use the function on a different data frame, like the `world1` data frame. Let’s recreate it:

```{code-cell} r
world = read.csv('world.txt',
   header=TRUE)
conts = read.csv('conts.txt',
   na.string='.')
world1 = merge(world,conts)
aggall(world1,'cont')
```

We’re close, but notice that there’s an `NA` for income for one of the continents. Since the `movies` data frame didn’t have any missing values, we overlooked that detail. The most important thing about writing functions is to remember that you can always modify them using either the `edit` or `fix` function. For example, if I type

```r
aggall = edit(aggall)
```

I’ll see the body of the `aggall` function in a text editor where I can modify it. In this case, I simply need to add the `na.rm=TRUE` argument to my call to `aggregate`, resulting in this new version of the function:

```r
function(df,grp){
   numcols = sapply(df,class) %in% c('integer','numeric')
   result = aggregate(df[,numcols],df[grp],mean,na.rm=TRUE)
   counts = as.data.frame(table(df[grp]))
   names(counts)[1] = grp
   merge(counts,result,sort=FALSE)
}
```

```{code-cell} r
:tag: remove-cell
source('aggall-fixed.r')
```

Testing it again on the `world1` data frame shows that we have solved the problem:

```{code-cell} r
aggall(world1,'cont')
```

## Sizes of Objects

Before we start looking at character manipulation, this is a good time to review the different functions that give us the size of an object.

1.  `length` - returns the length of a vector, or the total number of elements in a matrix (number of rows times number of columns). For a data frame, returns the number of columns.

2.  `dim` - for matrices and data frames, returns a vector of length 2 containing the number of rows and the number of columns. For a vector, returns NULL. The convenience functions `nrow` and `ncol` return the individual values that would be returned by `dim`.

3.  `nchar` - for a character string, returns the number of characters in the string. Returns a vector of values when applied to a vector of character strings. For a numeric value, `nchar` returns the number of characters in the printed representation of the number.

## Character Manipulation

While it’s quite natural to think of data as being numbers, manipulating character strings is also an important skill when working with data. We’ve already seen a few simple examples, such as choosing the right format for a character variable that represents a date, or using `table` to tabulate the occurences of different character values for a variable. Now we’re going to look at some functions in R that let us break apart, rearrange and put together character data.

One of the most important uses of character manipulation is “massaging” data into shape. Many times the data that is available to us, for example on a web page or as output from another program, isn’t in a form that a program like R can easily interpret. In cases like that, we’ll need to remove the parts that R can’t understand, and organize the remaining parts so that R can read them efficiently.

Let’s take a look at some of the functions that R offers for working with character variables:

- `paste` The `paste` function converts its arguments to character before operating on them, so you can pass both numbers and strings to the function. It concatenates the arguments passed to it, to create new strings that are combinations of other strings. `paste` accepts an unlimited number of unnamed arguments, which will be pasted together, and one or both of the arguments `sep=` and `collapse=`. Depending on whether the arguments are scalars or vectors, and which of `sep=` and `collapse=` are used, a variety of different tasks can be performed.

  1.  If you pass a single argument to `paste`, it will return a character representation:

      ```{code-cell} r
      paste('cat')
      ```

      ```{code-cell} r
      paste(14)
      ```

  2.  If you pass more than one scalar argument to `paste`, it will put them together in a single string, using the `sep=` argument to separate the pieces:

      ```{code-cell} r
      paste('stat',133,'assignment')
      ```

  3.  If you pass a vector of character values to `paste`, and the `collapse=` argument is not `NULL`, it pastes together the elements of the vector, using the `collapse=` argument as a separator:

      ```{code-cell} r
      paste(c('stat',133,'assignment'),collapse=' ')
      ```

  4.  If you pass more than one argument to `paste`, and any of those arguments is a vector, `paste` will return a vector as long as its’ longest argument, produced by pasting together corresponding pieces of the arguments. (Remember the recycling rule which will be used if the vector arguments are of different lengths.) Here are a few examples:

      ```{code-cell} r
      paste('x',1:10,sep='')
      ```

      ```{code-cell} r
      paste(c('x','y'),1:10,sep='')
      ```

- `grep` The `grep` function searches for patterns in text. The first argument to `grep` is a text string or regular expression that you’re looking for, and the second argument is usually a vector of character values. `grep` returns the indices of those elements of the vector of character strings that contain the text string. Right now we’ll limit ourselves to simple patterns, but later we’ll explore the full strength of commands like this with regular expressions.

  `grep` can be used in a number of ways. Suppose we want to see the countries of the world that have the world ’United’ in their names.

  ```{code-cell} r
  grep('United',world1$country)
  ```

  `grep` returns the indices of the observations that have ’United’ in their names. If we wanted to see the values of `country` that had ’United’ in their names, we can use the `value=TRUE` argument:

  ```{code-cell} r
  grep('United',world1$country,value=TRUE)
  ```

  Notice that, since the first form of `grep` returns a vector of indices, we can use it as a subscript to get all the information about the countries that have ’United’ in their names:

  ```{code-cell} r
  world1[grep('United',world1$country),]
  ```

  `grep` has a few optional arguments, some of which we’ll look at later. One convenient argument is `ignore.case=TRUE`, which, as the name implies will look for the pattern we specified without regard to case.

- `strsplit` `strsplit` takes a character vector, and breaks each element up into pieces, based on the value of the `split=` argument. This argument can be an ordinary text string, or a regular expression. Since the different elements of the vector may have different numbers of “pieces”, the results from `strsplit` are always returned in a list. Here’s a simple example:

  ```{code-cell} r
  mystrings = c('the cat in the hat','green eggs and ham','fox in socks')
  parts = strsplit(mystrings,' ')
  parts
  ```

  While we haven’t dealt much with lists before, one function that can be very useful is `sapply`; you can use `sapply` to operate on each element of a list, and it will, if possible, return the result as a vector. So to find the number of words in each of the character strings in `mystrings`, we could use:

  ```{code-cell} r
  sapply(parts,length)
  ```

- `substring` The `substring` function allows you to extract portions of a character string. Its first argument is a character string, or vector of character strings, and its second argument is the index (starting with 1) of the beginning of the desired substring. With no third argument, `substring` returns the string starting at the specified index and continuing to the end of the string; if a third argument is given, it represents the last index of the original string that will be included in the returned substring. Like many functions in R, its true value is that it is fully vectorized: you can extract substrings of a vector of character values in a single call. Here’s an example of a simple use of `substring`

  ```{code-cell} r
  strings = c('elephant','aardvark','chicken','dog','duck','frog')
  substring(strings,1,5)
  ```

  Notice that, when a string is too short to fully meet a substringing request, no error or warning is raised, and `substring` returns as much os the string as is there.

  Consider the following example, extracted from a web page. Each element of the character vector `data` consists of a name followed by five numbers. Extracting an individual field, say the field with the state names is straight forward:

  ```{code-cell} r
  data = c("Lyndhurst      Ohio          199.02  15,074  30  5   25",
           "Southport Town New York      217.69  11,025  24  4   20",
           "Bedford        Massachusetts 221.20  12,658  28  0   28")
  states = substring(data,16,28)
  states
  ```

  It is possible to extract all the fields at once, at the cost of a considerably more complex call to `substring`:

  ```{code-cell} r
  starts = c(1,16,30,38,46,50,54)
  ends   = c(14,28,35,43,47,50,55)
  ldata = length(data)
  lstarts = length(starts)
  x = substring(data,rep(starts,rep(ldata,lstarts)),rep(ends,rep(ldata,lstarts)))
  matrix(x,ncol=lstarts)
  ```

  Like many functions in R, `substring` can appear on the left hand side of an assignment statement, making it easy to change parts of a character string based on the positions they’re in. To change the third through fifth digits of a set of character strings representing numbers to 99, we could use:

  ```{code-cell} r
  nums = c('12553','73911','842099','203','10')
  substring(nums,3,5) = '99'
  nums
  ```

- `tolower`, `toupper` These functions convert their arguments to all upper-case characters or all lower-case characters, respectively

- `sub`, `gsub` These functions change a regular expression or text pattern to a different set of characters. They differ in that `sub` only changes the first occurence of the specified pattern, while `gsub` changes all of the occurences. Since numeric values in R cannot contain dollar signs or commas, one important use of `gsub` is to create numeric variables from text variables that represent numbers but contain commas or dollars. For example, in gathering the data for the world dataset that we’ve been using, I extracted the information about military spending from\
  <http://en.wikipedia.org/wiki/List_of_countries_by_military_expenditures>. Here’s an excerpt of some of the values from that page:

  ```{code-cell} r
  values = c('370,700,000,000','205,326,700,000','67,490,000,000')
  as.numeric(values)
  ```

  The presence of the commas is preventing R from being able to convert the values into actual numbers. `gsub` easily solves the problem:

  ```{code-cell} r
  as.numeric(gsub(',','',values))
  ```

## Working with Characters

As you probably noticed when looking at the above functions, they are very simple, and, quite frankly, it’s hard to see how they could really do anything complex on their own. In fact, that’s just the point of these functions – they can be combined together to do just about anything you would want to do. As an example, consider the task of capitalizing the first character of each word in a string. The `toupper` function can change the case of *all* the characters in a string, but we’ll need to do something to separate out the characters so we can get the first one. If we call `strsplit` with an empty string for the splitting character, we’ll get back a vector of the individual characters:

```{code-cell} r
str = 'sherlock holmes'
letters = strsplit(str,'')
letters
```

```{code-cell} r
theletters = letters[[1]]
```

Notice that `strsplit` always returns a list. This will be very useful later, but for now we’ll extract the first element before we try to work with its output.

The places that we’ll need to capitalize things are the first position in the vector or letters, and any letter that comes after a blank. We can find those positions very easily:

```{code-cell} r
wh = c(1,which(theletters == ' ') + 1)
wh
```

We can change the case of the letters whose indexes are in `wh`, then use `paste` to put the string back together.

```{code-cell} r
theletters[wh] = toupper(theletters[wh])
paste(theletters,collapse='')
```

Things have gotten complicated enough that we could probably stand to write a function:

```{code-cell} r
maketitle = function(txt){
  theletters = strsplit(txt,'')[[1]]
  wh = c(1,which(theletters  == ' ') + 1)
  theletters[wh] = toupper(theletters[wh])
  paste(theletters,collapse='')
}
```

Of course, we should always test our functions:

```{code-cell} r
maketitle('some crazy title')
```

Now suppose we have a vector of strings:

```{code-cell} r
titls = c('sherlock holmes','avatar','book of eli','up in the air')
```

We can always hope that we’ll get the right answer if we just use our function:

```{code-cell} r
maketitle(titls)
```

Unfortunately, it didn’t work in this case. Whenever that happens, `sapply` will operate on all the elements in the vector:

```{code-cell} r
sapply(titls,maketitle)
```

Of course, this isn’t the only way to solve the problem. Rather than break up the string into individual letters, we can break it up into words, and capitalize the first letter of each, then combine them back together. Let’s explore that approach:

```{code-cell} r
str = 'sherlock holmes'
words = strsplit(str,' ')
words
```

Now we can use the assignment form of the `substring` function to change the first letter of each word to a capital. Note that we have to make sure to actually return the modified string from our call to `sapply`, so we insure that the last statement in our function returns the string:

```{code-cell} r
sapply(words[[1]],function(w){substring(w,1,1) = toupper(substring(w,1,1));w})
```

Now we can `paste` the pieces back together to get our answer:

```{code-cell} r
res = sapply(words[[1]],function(w){substring(w,1,1) = toupper(substring(w,1,1));w})
paste(res,collapse=' ')
```

To operate on a vector of strings, we’ll need to incorporate these steps into a function, and then call `sapply`:

```{code-cell} r
mktitl = function(str){
   words = strsplit(str,' ')
   res = sapply(words[[1]],function(w){substring(w,1,1) = toupper(substring(w,1,1));w})
   paste(res,collapse=' ')
}
```

We can test the function, making sure to use a string different than the one we used in our initial test:

```{code-cell} r
mktitl('some silly string')
```

And now we can test it on the vector of strings:

```{code-cell} r
titls = c('sherlock holmes','avatar','book of eli','up in the air')
sapply(titls,mktitl)
```

How can we compare the two methods? The R function `system.time` will report the amount of time any operation in R uses. One important caveat – if you wish to assign an expression to a value in the `system.time` call, you must use the “`<-`” assignment operator, because the equal sign will confuse the function into thinking you’re specifying a named parameter in the function call. Let’s try `system.time` on our two functions:

```r
> system.time(one <- sapply(titls,maketitle))
   user  system elapsed 
  0.000   0.000   0.001 
> system.time(two <- sapply(titls,mktitl))
   user  system elapsed 
  0.000   0.000   0.002 
```

For such a tiny example, we can’t really trust that the difference we see is real. Let’s use the movie names from a previous example:

```{code-cell} r
movies = read.delim('movies.txt',
sep='|',stringsAsFactors=FALSE)
nms = tolower(movies$name)
```

```r
> system.time(one <- sapply(nms,maketitle))
   user  system elapsed 
  0.044   0.000   0.045 
> system.time(two <- sapply(nms,mktitl))
   user  system elapsed 
  0.256   0.000   0.258 
```

```{code-cell} r
:tag: remove-cell
one <- sapply(nms,maketitle)
two <- sapply(nms,mktitl)
```

It looks like the first method is better than the second. Of course, if they don’t get the same answer, it doesn’t really matter how fast they are. In R, the `all.equal` function can be used to see if things are the same:

```{code-cell} r
all.equal(one,two)
```

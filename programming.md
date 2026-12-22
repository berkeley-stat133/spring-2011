---
title: Programming
kernelspec:
  name: ir
  display_name: R
---

```{code-cell} r
:tag: remove-cell
setwd('data')
```

## Operating on Groups of Data

We’ve already seen how the `aggregate` function let’s us calculate data summaries for groups in our data. For example, using the `world` data set, we could find the average value of each variable, broken down by continent:

```{code-cell} r
world = read.csv('world2.txt',na.strings='.',comment='#')
names(world)
```

```{code-cell} r
aggregate(world[,-c(1,2,8)],world['cont'],mean,na.rm=TRUE)
```

Since the `aggregate` function requires the grouping variables to be in a list, I took advantage of the fact that data frames are also lists, and passed a single element (using single brackets) to `aggregate`. Alternatively, I could have used a list directly:

```{code-cell} r
aggregate(world[,-c(1,2,8)],list(world$cont),mean,na.rm=TRUE)
```

I would need to name the list element in order for its column in the output to be properly labeled.

Now suppose I’d like to calculate both the mean and the median for each continent:

```{code-cell} r
answer = aggregate(world[,-c(1,2,8)],world['cont'],function(x)c(mean(x,na.rm=TRUE),
        median(x,na.rm=TRUE)))
answer
```

There are eleven columns in the data, but when we look at the dimensions of the result, things seem strange:

```{code-cell} r
dim(answer)
```

That’s because `aggregate` stores each set of the two values returned from the function we passed to it in matrices inside the `answer` data frame:

```{code-cell} r
sapply(answer,class)
```

```{code-cell} r
names(answer)
```

```{code-cell} r
answer[,2]
```

This actually makes it pretty easy to access the values that we want. For example, suppose we want the mean for the variable `military`. Since the mean was the first element returned by the function we passed to `aggregate`, it’s the first column in the `military` matrix:

```{code-cell} r
data.frame(answer$cont,military.mean=answer$military[,1])
```

The output from `aggregate` is often easier to use if we give names to the values calculated by the function we pass to aggregate. For example, if we call aggregate like this:

```{code-cell} r
answer = aggregate(world[,-c(1,2,8)],world['cont'],function(x)c(mean=mean(x,na.rm=TRUE),
              median=median(x,na.rm=TRUE)))
answer
```

Now we can say, for example:

```{code-cell} r
data.frame(cont=answer$cont,literacy.median=answer$literacy[,'median'])
```

Another way to manage the output from aggregate takes advantage of the fact that when the `data.frame` function is called with multiple data frames, it doesn’t store the data frames as separate columns, but rather makes one big data frame with lots of columns. So if we convert each of the matrices to data frames we can combine all of them into one big data frame:

```{code-cell} r
answer1 = data.frame(answer[,1],data.frame(answer[,2]),data.frame(answer[,3]),
         data.frame(answer[,4]),data.frame(answer[,5]),data.frame(answer[,6]))
answer1
```

```{code-cell} r
dim(answer1)
```

We’d need to rename the columns, but there are now actually eleven columns as we would expect. Of course, we wouldn’t want to do all that typing in practice. We would use some of R’s powerful tools to automate the process. For example, we could try to use `sapply` to convert all the matrices to data frames

```{code-cell} r
sapply(answer[,-1],data.frame)
```

As we’ve seen before this is usually an indication that `sapply` has simplified things too much. If we try `lapply`, this is what we get:

```{code-cell} r
lapply(answer[,-1],data.frame)
```

We can convert the list to a data frame as follows:

```{code-cell} r
answer1= data.frame(answer[1],lapply(answer[,-1],data.frame))
answer1
```

As is often the case, R takes care of the names more effectively than if we labouriously combined everything by hand. All that would be left to make this a truly useful display is to add the number of countries in each continent. Since this will be the same for each variable, it’s usually not a good idea to return this value in the function you pass to aggregate. Instead, we can use the `table`, `as.data.frame`, and `merge` functions as follows:

```{code-cell} r
counts = as.data.frame(table(world$cont))
names(counts) = c('cont','N')
merge(counts,answer1)
```

Even though `aggregate` can handle cases with more than one value being calculated, it still can only work with one variable at a time. There are two approaches to solve the cases where you need to work with more than one variable. The first, uses the `split` function that we’ve seen for making boxplots. Suppose we want to find the two variables with the highest correlation within each continent. First, we can write a function that will find the variables for with the highest correlation in a data frame:

```{code-cell} r
hicorr = function(x){
      x = x[,sapply(x,function(col)mode(col) == 'numeric' & class(col) != 'factor')]
      cc = cor(x,use='complete.obs')
      diag(cc) = 0
      wh = which(cc == max(cc),arr.ind=TRUE)
      c(rownames(cc)[wh[1]],colnames(cc)[wh[2]])
}
```

Now we can use `sapply` and `split` to find the variables with the highest correlation in each continent:

```{code-cell} r
as.data.frame(t(sapply(split(world,world$cont),hicorr)))
```

The other way to solve problems like this is with the `by` function. The `by` function produces nicely formatted output, but its output can be manipulated if necessary. Here’s the basic approach for a problem like this.

```{code-cell} r
byvals = by(world,world$cont,hicorr)
byvals
```

Since each piece of the `byvals` object looks like part of a data frame we want, we can use `do.call` with rbind:

```{code-cell} r
ans = do.call(rbind,byvals)
ans
```

As another example of `do.call`, consider the task of sorting a data frame by its first column, then using the second column to break any ties, and so on for each ofthe columns of the data frame. For example:

```{code-cell} r
:tag: remove-cell
set.seed(133)
```

```{code-cell} r
x = data.frame(matrix(sample(1:5,100,replace=TRUE),ncol=5))
head(x)
```

Since a data frame is a list, with each element representing a column, we can order the data frame as follows:

```{code-cell} r
x[do.call(order,x),]
```

Another interesting R function is `Reduce`. This function works with any binary function, that is, one which accepts two arguments, and repeatedly applies the binary function until the list is reduced to a single answer. One of the most important uses of `Reduce` is to merge more than two data frames at a time. Suppose we have three data frames that we wish to merge:

```{code-cell} r
one = data.frame(id=sample(LETTERS[1:10]),a=rnorm(10))
two = data.frame(id=sample(LETTERS[1:10]),b=rnorm(10))
three = data.frame(id=sample(LETTERS[1:10]),c=rnorm(10))
```

Of course, we could call `merge` twice:

```{code-cell} r
both = merge(one,two)
both = merge(both,three)
```

But what if we had 20 such data frames:

```{code-cell} r
twenty = lapply(letters[1:20],function(i){
                      z = data.frame(id=sample(LETTERS[1:10]),rnorm(10))
                      names(z)[2] = i
                      z})
twenty[[1]]
```

```{code-cell} r
twenty[[2]]
```

We simply pass `Reduce` the `merge` function and the list of data frames, and it does the rest:

```{code-cell} r
all = Reduce(merge,twenty)
head(all)
```

Another useful R function is `reshape`. This function reorganizes data in either the so-called wide or long format. In the wide format, all observations for a single individual are recorded in one row of a data frame, while in the long view, each observation is a separate row, with an additional variable to identify the observation. For example, here is a data set, in long format, representing test scores on several different observations:

```{code-cell} r
data = data.frame(id=rep(1:3,rep(3,3)),time=rep(1:3,3),x=rnorm(9))
data
```

To convert to wide format, the following statements could be used:

```{code-cell} r
reshape(data,idvar='id',timevar='time',v.names='x',direction='wide')
```

Notice that not all possible combinations of observations need to be present:

```{code-cell} r
data1 = data[-7,]
reshape(data1,idvar='id',timevar='time',v.names='x',direction='wide')
```

The missing observations are represented as `NA` in the output data frame.

To illustrace the wide-to-long transformation, consider the following data:

```{code-cell} r
data = data.frame(id = rep(1:3),x1=c(1,2,3),x2=c(10,20,30),x3=c(100,200,300))
data
```

```{code-cell} r
reshape(data,idvar='id',varying=list(c('x1','x2','x3')),direction='long')
```

The trickiest part is noticing that the names of the three varying variables have to be placed in a list.

As another example of the use of reshape, consider a study looking at the BMI (Body Mass Index) of girls over time, measured for two different races. This data can be found in a tab-delimited file at <http://www.stat.berkeley.edu/classes/s133/data/bmi.tab>. The variables in the file are `ID`, `RACE`, `BMI`, and `VISIT`. Suppose we wish to produce a plot of the average BMI versus visit, with separate lines for the two races. We could use `xyplot` from the `lattice` package as follows:

```{code-cell} r
:label: fig-bmi
:class: plot-below
bmi = read.delim('bmi.tab')
avgbmi = aggregate(list(BMI=bmi$BMI),list(Race=bmi$RACE,Visit=bmi$VISIT),
                    mean,na.rm=TRUE)
library(lattice)
xyplot(BMI~Visit,group=Race,type='l',auto.key=TRUE,
       main='BMI vs. Visit',data=avgbmi)
```

The plot appears below:

![](#fig-bmi)

Now suppose we wish to calculate the correlations between the BMIs at the different visits. The `cor` function expects all of the variables for which we want the correlations to be separate columns in the data frame we pass to the function. We can rearrange the data to make it suitable for calculating the correlations by calling `reshape` as follows:

```{code-cell} r
bmi1 = reshape(bmi,idvar=c('ID','RACE'),timevar='VISIT',v.names='BMI',
               direction='wide')
```

We can now calculate the correlations by race:

```{code-cell} r
by(bmi1,bmi1$RACE,function(x)cor(x[,-c(1,2)],use='complete.obs'))
```

Not surprisingly, there’s a very high correlation between the BMI at the different visits for both races.

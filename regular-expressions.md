---
title: Regular Expressions
kernelspec:
  name: ir
  display_name: R
---

```{code-cell} r
:tag: remove-cell
setwd('data')
```

## Regular Expressions

Regular expressions are a method of describing patterns in text that’s far more flexible than using ordinary character strings. While an ordinary text string is only matched by an exact copy of the string, regular expressions give us the ability to describe what we want in more general terms. For example, while we couldn’t search for email addresses in a text file using normal searches (unless we knew every possible email address), we can describe the general form of an email address (some characters followed by an “`@`” sign, followed by some more characters, a period, and a few more characters. through regular expressions, and then find all the email addresses in the document very easily.

Another handy feature of regular expressions is that we can “tag” parts of an expression for extraction. If you look at the HTML source of a web page (for example, by using View-\>Source in a browser, or using `download.file` in R to make a local copy), you’ll notice that all the clickable links are represented by HTML like:

```html
<a href="http://someurl.com/somewhere">
```

It would be easy to search for the string `href=` to find the links, but what if some webmasters used something like

```html
<a href  = 'http://someurl.com/somewhere'>
```

Now a search for `href=` won’t help us, but it’s easy to express those sorts of choices using regular expressions.

There are a lot of different versions of regular expressions in the world of computers, and while they share the same basic concepts and much of the same syntax, there are irritating differences among the different versions. If you’re looking for additional information about regular expressions in books or on the web, you should know that, in addition to basic regular expresssions, recent versions of R also support perl-style regular expressions. (perl is a scripting language whose creator, Larry Wall, developed some attractive extensions to the basic regular expression syntax.) Some of the rules of regular expressions are laid out in very terse language on the R help page for `regex` and `regexpr`. Since regular expressions are a somewhat challenging topic, there are many valuable resources on the internet.

Before we start, one word of caution. We’ll see that the way that regular expressions work is that they take many of the common punctuation symbols and give them special meanings. Because of this, when you want to refer to one of these symbols literally (that is, as simply a character like other characters), you need to precede those symbols with a backslash (`\`). But backslashes already have a special meaning in character strings; they are used to indicate control characters, like tab (`\t`), and newline (`\n`). The upshot of this is that when you want to type a backslash to keep R from misinterpreting certain symbols, you need to precede it with *two* backslashes in the input. By the way, the characters for which this needs to be done are:

```
 
        . ^ $ + ? * ( ) [ ] { } | \
```

To reiterate, when any of these characters is to be interpreted literally in a regular expression, they must be preceded by two backslashes when they are passed to functions in R. If you’re not sure, it’s almost always safe to add a backslash (by typing two backslashes) in front of a character – if it’s not needed, it will be ignored.

Regular expressions are constructed from three different components: literal characters, which will only be matched by the identical literal character, character classes, which are matched by more than one characters, and modifiers which operate on characters, character classes, or combinations of the two. A character class consists of an opening square bracket (`[`), one or more characters, and a closing square bracket (`]`), and is matched by any of the characters between the brackets. If the first character inside the brackets is the caret (`^`), then the character class is matched by anything *except* the other characters between the brackets. Ranges are allowed in character classes and one of the most important examples is `[0-9]`, a character class matched by any of the digits from 0 to 9. Other ranges of characters include `[a-z]`, all the lower case letters, and `[A-Z]`, all the uppercase letters.

There are also some shortcuts for certain character classes that you may or may not find useful. They’re summarized in the following table.

|     Symbol     | Matches              |     Symbol     | Matches           |
|:--------------:|:---------------------|:--------------:|:------------------|
| $\backslash$ w | Alphanumerics and \_ | $\backslash$ W | Non-alphanumerics |
| $\backslash$ d | Digits               | $\backslash$ D | Non-digits        |
| $\backslash$ s | Whitespace           | $\backslash$ S | Non-whitespace    |

Like other cases in R where backslashes need to be interpreted literally, we have to include two backslashes to use the above shortcuts.

## Regular Expressions

The period (`.`) represents the wildcard character. Any character (except for the newline character) will be matched by a period in a regular expression; when you literally want a period in a regular expression you need to precede it with a backslash.

Many times you’ll need to express the idea of the beginning or end of a line or word in a regular expression. For example, you may be looking for a line number at the beginning of a line, or only be interested in searching for a string if it’s at the end of a line. The carat (`^`) represents the beginning of a line in a regular expression, and the dollar sign (`$`) represents the end of a line. To specify that the regular expression you’re looking for is a word (i.e. it’s surrounded by white space, punctuation or line beginnings and endings), surround the regular expression with escaped angle brackets (`\<` and `\>`).

One of the most powerful features in regular expressions is being able to specify that you’re interested in patterns which may be variable. In the previous example regarding extracting links through the `href=` argument, we’d like to be able to find a reference no matter how many spaces there are between the `href` and the `=`. We also might want to account for the fact that quotes around the url are sometimes omitted. There are a few characters that act as modifiers to the part of the regular expression that precedes them, summarized in the table below.

| Modifier | Meaning                    |
|:---------|:---------------------------|
| `*`      | zero or more               |
| `?`      | zero or one                |
| `+`      | one or more                |
| `{n}`    | exactly n occurences       |
| `{n,}`   | at least n occurences      |
| `{n,m}`  | between n and m occurences |

The first three modifiers in the above table are the most important ones; the others are used much less often. Let’s return to the idea of looking for email addresses. Here’s a regular expression that will match most email addresses: `[-A-Za-z0-9_.%]+@[-A-Za-z0-9_.%]+\.[A-Za-z]+` . In words we could read the regular expression as “one or more occurences of the characters between the brackets literally followed by an `@`-sign, followed by one or more characters between the brackets, literally followed by a period, and completed by one or more letters from among A-Z and a-z. You can simplify things by specifying `ignore.case=TRUE` to most R functions that deal with regular expressions; in that case you would only have to put either `A-Z` or `a-z` in the character class, and it would still match both upper or lower case letters.

If we use the regular expression in a call to grep, it will find all of the elements in a character vector that contain an email address:

```{code-cell} r
chk = c('abc noboby@stat.berkeley.edu','text with no email',
'first me@mything.com also you@yourspace.com')
grep('[-A-Za-z0-9_.%]+@[-A-Za-z0-9_.%]+\\.[A-Za-z]+',chk)
```

Since regular expressions in R are simply character strings, we can save typing by storing regular expressions in variables. For example, if we say:

```{code-cell} r
emailpat = '[-A-Za-z0-9_.%]+@[-A-Za-z0-9_.%]+\\.[A-Za-z]+'
```

then we can use the R variable `emailpat` in place of the full regular expression. (If you use this technique, be sure to modify your stored variable when you change your regular expression.)

To actually get to the regular expressions, we can use the `gregexpr` function, which provides more information about regular expression matches. First, let’s see what the output from `gregexpr` looks like:

```{code-cell} r
gregout = gregexpr(emailpat,chk)
gregout
```

First, notice that, since there may be a different number of regular expressions found in different lines, `gregexpr` returns a list. In each list element is a vector of starting points where regular expressions were found in the corresponding input string. In addition, there is additional information stored as an attribute, which is part of the value, but which doesn’t interfere if we try to treat the value as if it was simply a vector. The `match.length` attribute is another vector, of the same length as the vector of starting points, telling us how long each match was. Concentrating on the first element, we can use the `substring` function to extract the actual address as follows:

```{code-cell} r
substring(chk[1],gregout[[1]],gregout[[1]] + attr(gregout[[1]],'match.length') - 1)
```

To make it a little easier to use, let’s make a function that will do the extraction for us:

```{code-cell} r
getexpr = function(s,g)substring(s,g,g + attr(g,'match.length') - 1)
```

Now it’s a little easier to get what we’re looking for:

```{code-cell} r
getexpr(chk[2],gregout[[2]])
```

```{code-cell} r
getexpr(chk[3],gregout[[3]])
```

To use the same idea on an entire vector of character strings, we could either write a loop, or use the `mapply` function. The `mapply` function will repeatedly call a function of your choice, cycling through the elements in as many vectors as you provide to the function. To use our `getexpr` function with `mapply` to extract all of the email addresses in the `chk` vector, we could write:

```{code-cell} r
emails = mapply(getexpr,chk,gregout)
emails
```

Notice that `mapply` uses the text of the original character strings as names for the list it returns; this may or may not be useful. To remove the names, use the assignment form of the `names` function to set the names to `NULL`

```{code-cell} r
names(emails) = NULL
emails
```

The value that `mapply` returns is a list, the same length as the vector of input strings (`chk` in this example), with an empty string where there were no matches. If all you wanted was a vector of all the email addresses, you could use the `unlist` function:

```{code-cell} r
unlist(emails)
```

The empty strings can be removed in the usual way:

```{code-cell} r
emails = emails[emails != '']
```

or

```{code-cell} r
emails = subset(emails,emails != '')
```

Suppose we wanted to know how many emails there were in each line of the input text (`chk`). One idea that might make sense is to find the length of each element of the list that the `getexpr` function returned:

```{code-cell} r
emails = mapply(getexpr,chk,gregout)
names(emails) = NULL
sapply(emails,length)
```

The problem is that, in order to maintain the structure of the output list, `mapply` put an empty (length 0) string in the second position of the list, so that `length` sees at least one string in each element of the list. The solution is to write a function that modifies the `length` function so that it only returns the length if there are some characters in the strings for a particular list element. (We can safely do this since we’ve already seen that there will always be at least one element in the list. We can use the `if` statement to do this:

```{code-cell} r
sapply(emails,function(e)if(nchar(e[1]) > 0)length(e) else 0)
```

## How matches are found

Regular expressions are matched by starting at the beginning of a string and seeing if a possible match might begin there. If not, the next character in the string is examined, and so on; if the end of the string is reached, then no match is reported.

Let’s consider the case where there is a potential match. The regular expression program remembers where the beginning of the match was and starts checking the characters to the right of that location. As long as the expression continues to be matched, it will continue, adding more characters to the matched pattern until it reaches a point in the string where the regular expression is no longer matched. At that point, it backs up until things match again, and it checks to see if the entire regular expression has been matched. If it has, it reports a match; otherwise it reports no match.

While the specifics of this mechanism will rarely concern you when you’re doing regular expression matches, there is one important point that you should be aware of. The regular expression program is always going to try to find the longest match possible. This means if you use the wildcard character, `.`, with the “one or more” modifier, `*`, you may get more than you expected.

:::{note} Editor's note
The `*` modifier means “zero or more”, as shown in the table of modifiers above. The same applies to the description of `<.*>` below. “One or more” is `+`.
:::

Suppose we wish to remove HTML markup from a web page, in order to extract the information that’s on the page. All HTML markup begins with a left angle bracket (`<`) and ends with a right angle bracket (`>`), and has markup information in between. Before diving in and trying to remove the markup, let’s make sure we can find it correctly. An obvious (but ill-advised) choice for the regular expression is `<.*>`. In words it means “a literal left angle bracket, followed by one or more of any character, followed by a literal right angle bracket”. Let’s see how effective it is:

```{code-cell} r
htmls = c('This is an image: <IMG SRC="img/rxb.gif">',
          '<a href="somepage.html">click here</a>')
grep('<.*>',htmls)
```

We’ve matched both pieces, but what have we really got? We can apply our `mapply`-based solution to see the actual strings that were matched:

```{code-cell} r
getexpr = function(s,g)substring(s,g,g + attr(g,'match.length') - 1)
matches = mapply(getexpr,htmls,gregexpr('<.*>',htmls))
names(matches) = NULL
matches
```

The first match worked fine, but the second match went right past the end of the first piece of markup, and included the second piece in it. For this reason, regular expressions are said to be greedy – they will always try to find the longest pattern that satisfies the match. Fixing problems like this is pretty easy – we just have to think about what we really want to match. In this case, we don’t want zero or more occurences of anything; what we want is zero or more occurences of anything *except* a right angle bracket. As soon as we see the first right angle bracket after the left angle bracket we want to stop. Fortunately, it’s very easy to express ideas like this with negated character classes. In this case, we simply replace the period with `[^>]`:

```{code-cell} r
matches = mapply(getexpr,htmls,gregexpr('<[^>]*>',htmls))
names(matches) = NULL
matches
```

The two pieces of markup in the second element of `htmls` are now correctly found.

Another way to solve the problem of greedy regular expressions is to use a feature of regular expressions invented by Larry Wall, the creator of perl. His idea was to use the question mark (`?`) after an asterisk (`*`) or plus sign (`+`) to indicate that you want a *non-greedy* match, that is, to search for the smallest string which will match the pattern. Recent versions of R have incorporated these features into their regular expression support. So an alternative to the solution shown above is:

```{code-cell} r
matches = mapply(getexpr,htmls,gregexpr('<.*?>',htmls))
```

## Tagging and Backreferences

Consider again the problem of looking for email addresses. The regular expression that we wrote is exactly what we want, because we don’t care what’s surrounding the email address. But in many cases, the only way we can find what we want is to specify the surroundings of what we’re looking for. Suppose we wish to write a program that will find all of the links (URLs that can be reached by clicking some text on the page) of a web page. A line containing a link may look something like this:

```html
<a href="http://www.stat.berkeley.edu">UC Berkeley Stat Dept Home Page</a><br />
```

Finding the links is very easy; but our goal here is to extract the links themselves. Notice that there’s no regular expression that can match just the link; we need to use some information about the context in which it’s found, and when we extract the matched expression there will be extra characters that we really don’t want. To handle this problem, parentheses can be used to surround parts of a regular expression that we’re really interested in, and tools exist to help us get those parts separated from the overall expression. In R, the only functions that can deal with these tagged expressions are `sub` and `gsub`, so to take take advantage of them, you may have to first extract the regular expressions with the methods we’ve already seen, and then apply `sub` or `gsub`. To illustrate, let’s compose a simple regular expression to find links. I don’t need to worry about the case of the regular expression, because the `grep`, `sub`, `gsub` and `gregexpr` functions all support the `ignore.case=` argument. Notice that I’ve surrounded the part we want (`[^"'>]+`) in parentheses. This will allow me to refer to this tagged expression as `\1` in a call to `gsub`. (Additional tagged expressions will be refered to as `\2`, `\3`, etc.) Using this pattern, we can first find all the chunks of text that have our links embedded in them, and then use `gsub` to change the entire piece to just the part we want:

:::{note} Editor's note
R now has other functions that can extract tagged expressions, such as `regexec` used with `regmatches`.
:::

```{code-cell} r
link = '<a href="http://www.stat.berkeley.edu">UC Berkeley Stat Dept Home Page</a><br />'
gregout = gregexpr('href *= *["\']?([^"\'>]+)["\']? *>',link,ignore.case=TRUE)
thematch = mapply(getexpr,link,gregout)
answer = gsub('href *= *["\']?([^"\'>]+)["\']? *>','\\1',thematch,ignore.case=TRUE)
names(answer) = NULL
answer
```

## Getting Text into R

Up until now, we’ve been working with text that’s already been formatted to make it easy for R to read, and `scan` or `read.table` (and its associated wrapper functions) have been sufficient to take care of things. Now we want to treat our input as raw text; in other words, we don’t want R to assume that the data is in any particular form. The main function for taking care of this in R is `readLines`. In the simplest form, you pass `readLines` the name of a URL or file that you want to read, and it returns a character vector with one element for each line of the file or url, containing the contents of each line. An optional argument to `readLines` specifies the number of lines you want to read; by default it’s set to `-1`, which means to read all available lines. `readLines` removes the newline at the end of each line, but otherwise returns the text exactly the way it was found in the file or URL.

`readLines` also accepts connections, which are objects in R that represent an alternative form of input, such as a pipe or a zipped file. Take a look at the help file for `connections` for more information on this capability.

For moderate-sized problems that aren’t too complex, using `readLines` in its default mode (reading all the lines of input into a vector of character strings) will usually be the best way to solve your problem, because most of the functions you’ll use with such data are vectorized, and can operate on every line at once. As a simple example, suppose we wanted to get the names of all the files containing notes for this class. A glance at the page <http://www.stat.berkeley.edu/classes/s133/schedule.html> indicates that all the online notes can be found on lines like this one:

```html
<tr><td> Jan 23 </td><td> <a href="Unix.html">Introduction to UNIX</a></td></tr>
```

We can easily extract the names of the note files using the `sub` function (since there is only one link per line, we don’t need to use `gsub`, although we could).

The first step is to create a vector of character strings that will represents the lines of the URL we are trying to read. We can simply pass the URL name to `readLines`:

```{code-cell} r
x = readLines('schedule.html')
```

Next, we can write a regular expression that can find the links. Note that the pattern that we want (i.e. the name of the file referenced in the link) has been tagged with parentheses for later extraction. By using the caret (`^`) and dollar sign (`$`) we can describe our pattern as an entire line – when we substitute the tagged expression for the pattern we’ll have just what we want. I’ll also add the basename of the files so that they could be, for example, entered into a browser.

```{code-cell} r
baseurl = 'http://www.stat.berkeley.edu/classes/s133'
linkpat = '^.*<td> *<a href=["\'](.*)["\']>.*$'
x = readLines('schedule.html')
y = grep(linkpat,x,value=TRUE)
paste(baseurl,sub(linkpat,'\\1',y),sep='/')
```

## Examples of Reading Web Pages with R

As an example of how to extract information from a web page, consider the task of extracting the spring baseball schedule for the Cal Bears from <http://calbears.cstv.com/sports/m-basebl/sched/cal-m-basebl-sched.html> .

## Reading a web page into R

Read the contents of the page into a vector of character strings with the `readLines` function:

```r
> thepage = readLines('http://calbears.cstv.com/sports/m-basebl/sched/cal-m-basebl-sched.html')
Warning message:
In readLines("http://calbears.cstv.com/sports/m-basebl/sched/cal-m-basebl-sched.html") :
  incomplete final line found on 'http://calbears.cstv.com/sports/m-basebl/sched/cal-m-basebl-sched.html'
```

The warning messages simply means that the last line of the web page didn’t contain a newline character. This is actually a good thing, since it usually indicates that the page was generated by a program, which generally makes it easier to extract information from it.

*Note:* When you’re reading a web page, make a local copy for testing; as a courtesy to the owner of the web site whose pages you’re using, don’t overload their server by constantly rereading the page. To make a copy from inside of R, look at the `download.file` function. You could also save a copy of the result of using `readLines`, and practice on that until you’ve got everything working correctly.

Now we have to focus in on what we’re trying to extract. The first step is finding where it is. If you look at the web page, you’ll see that the title “Opponent / Event” is right above the data we want. We can locate this line using the `grep` function:

```r
> grep('Opponent / Event',thepage)
[1] 513
```

If we look at the lines following this marker, we’ll notice that the first date on the schedule can be found in line 536, with the other information following after:

```r
> thepage[536:545]
 [1] "      <td class=\"row-text\">02/20/11</td>"        
 [2] "      "                                            
 [3] "      <td class=\"row-text\">vs. Utah</td>"        
 [4] "      "                                            
 [5] "      <td class=\"row-text\">Berkeley, Calif.</td>"
 [6] "      "                                            
 [7] "      <td class=\"row-text\">W, 7-0</td>"          
 [8] "      "                                            
 [9] "      </tr>"                                       
[10] "      "                                            
```

Based on the previous step, the data that we want is always preceded by the HTML tag “`<td class="row-text">`”, and followed by “`</td>`”. Let’s grab all the lines that have that pattern:

```r
> mypattern = '<td class="row-text">([^<]*)</td>'
> datalines = grep(mypattern,thepage[536:length(thepage)],value=TRUE)
```

I used `value=TRUE`, so I wouldn’t have to worry about the indexing when I restricted myself to the lines from 550 on. Also notice that I’ve already tagged the part that I want, in preparation to the final call to `gsub`.

:::{note} Editor's note
The code above starts at line 536, not 550.
:::

Now that I’ve got the lines where my data is, I can use `gregexpr`, then `getexpr` (from the previous lecture), and `gsub` to extract the information without the HTML tags:

```r
> getexpr = function(s,g)substring(s,g,g+attr(g,'match.length')-1)
> gg = gregexpr(mypattern,datalines)
> matches = mapply(getexpr,datalines,gg)
> result = gsub(mypattern,'\\1',matches)
> names(result) = NULL
> result[1:10]
 [1] "02/19/11"      "vs. Utah"      "Evans Diamond" "1:00 p.m. PT" 
 [5] "02/20/11"      "vs. Utah"      "Evans Diamond" "1:00 p.m. PT" 
 [9] "02/22/11"      "at Stanford"  
```

It seems pretty clear that we’ve extracted just what we wanted – to make it more usable, we’ll convert it to a data frame and provide some titles. Since it’s hard to describe how to convert a vector to a data frame, we’ll use a matrix as an intermediate step. Since there are four pieces of information (columns) for each game (row), a matrix is a natural choice:

```r
> schedule = as.data.frame(matrix(result,ncol=4,byrow=TRUE)) 
> names(schedule) = c('Date','Opponent','Location','Result') 
> head(schedule)
      Date                 Opponent         Location        Result
1 02/19/11                 vs. Utah    Evans Diamond  1:00 p.m. PT
2 02/20/11                 vs. Utah    Evans Diamond  1:00 p.m. PT
3 02/22/11              at Stanford Stanford, Calif.  5:30 p.m. PT
4 02/25/11      at Coastal Carolina     Conway, S.C.  4:00 p.m. ET
5 02/26/11         vs. Kansas State     Conway, S.C. 11:00 a.m. ET
6   &nbsp; vs. North Carolina State     Conway, S.C. 11:30 a.m. ET
```

## Another Example

At <http://www.imdb.com/chart> is a box-office summary of the ten top movies, along with their gross profits for the current weekend, and their total gross profits. We would like to make a data frame with that information. As always, the first part of the solution is to read the page into R, and use an anchor to find the part of the data that we want. In this case, the table has column headings, including one for “Rank”.

```r
> x = readLines('http://www.imdb.com/chart/')
> grep('Rank',x)
[1] 1294 1546 1804
```

Starting with line 1294 we can look at the data to see where the information is. A little experimentation shows that the useful data starts on line 1310:

```r
> x[1310:1318]
 [1] "      <td class=\"chart_even_row\">"                                                 
 [2] "          <a href=\"/title/tt0990407/\">The Green Hornet</a> (2011)"                 
 [3] "      </td>"                                                                         
 [4] "      <td class=\"chart_even_row\" style=\"text-align: right; padding-right: 20px\">"
 [5] "          $33.5M"                                                                    
 [6] "      </td>"                                                                         
 [7] "      <td class=\"chart_even_row\" style=\"text-align: right\">"                     
 [8] "          $40M"                                                                      
 [9] "      </td>"                                                                         
[10] "    </tr>"                                               
```

There are two types of lines that contain useful data: the ones with the title, and the ones that begin with some blanks followed by a dollar sign. Here’s a regular expression that will pull out both those lines:

```r
> goodlines = '<a href="/title[^>]*>(.*)</a>.*$|^ *\\$'
> try = grep(goodlines,x,value=TRUE)
```

Looking at the beginning of `try`, it seems like we got what we want:

```r
> try[1:10]
 [1] "          <a href=\"/title/tt1564367/\">Just Go with It</a> (2011)"               
 [2] "          $30.5M"                                                                 
 [3] "          $30.5M"                                                                 
 [4] "          <a href=\"/title/tt1702443/\">Justin Bieber: Never Say Never</a> (2011)"
 [5] "          $29.5M"                                                                 
 [6] "          $30.3M"                                                                 
 [7] "          <a href=\"/title/tt0377981/\">Gnomeo &#x26; Juliet</a> (2011)"          
 [8] "          $25.4M"                                                                 
 [9] "          $25.4M"                                                                 
[10] "          <a href=\"/title/tt1034389/\">The Eagle</a> (2011)"                     
```

Sometimes the trickiest part of getting the data off a webpage is figuring out exactly the part you need. In this case, there is a lot of extraneous information after the table we want. By examining the output, we can see that we only want the first 30 entries. We also need to remove the extra information from the title line. We can use the `sub` function with a modified version of our regular expression:

```r
> try = try[1:30]
> try = sub('<a href="/title[^>]*>(.*)</a>.*$','\\1',try)
> head(try)
[1] "          Just Go with It"               
[2] "          $30.5M"                        
[3] "          $30.5M"                        
[4] "          Justin Bieber: Never Say Never"
[5] "          $29.5M"                        
[6] "          $30.3M"                        
```

Once the spaces at the beginning of each line are removed, we can rearrange the data into a 3-column data frame:

```r
> try = sub('^ *','',try)
> movies = data.frame(matrix(try,ncol=3,byrow=TRUE))
> names(movies) = c('Name','Wkend Gross','Total Gross')
> head(movies)
                            Name Wkend Gross Total Gross
1                Just Go with It      $30.5M      $30.5M
2 Justin Bieber: Never Say Never      $29.5M      $30.3M
3           Gnomeo &#x26; Juliet      $25.4M      $25.4M
4                      The Eagle      $8.68M      $8.68M
5                   The Roommate      $8.13M      $25.8M
6         The King&#x27;s Speech      $7.23M      $93.7M
```

We can replace the special characters with the following code:

```r
> movies$Name = sub('&#x26;','&',movies$Name)
> movies$Name = sub('&#x27;','\'',movies$Name)
```

## Dynamic Web Pages

While reading data from static web pages as in the previous examples can be very useful (especially if you’re extracting data from many pages), the real power of techniques like this has to do with dynamic pages, which accept queries from users and return results based on those queries. For example, an enormous amount of information about genes and proteins can be found at the National Center of Biotechnology Information website (<http://www.ncbi.nlm.nih.gov/>), much of it available through query forms. If you’re only performing a few queries, it’s no problem using the web page, but for many queries, it’s beneficial to automate the process.

Here is a simple example that illustrate the concept of accessing dynamic information from web pages. The page <http://finance.yahoo.com> provides information about stocks; if you enter a stock symbol on the page, (for example `aapl` for Apple Computer), you will be directed to a page whose URL (as it appears in the browser address bar) is

```
http://finance.yahoo.com/q?s=aapl&x=0&y=0
```

The way that stock symbols are mapped to this URL is pretty obvious. We’ll write an R function that will extract the current price of whatever stock we’re interested in.

The first step in working with a page like this is to download a local copy to play with, and to read the page into a vector of character strings:

```r
> download.file('http://finance.yahoo.com/q?s=aapl&x=0&y=0','quote.html')
trying URL 'http://finance.yahoo.com/q?s=aapl&x=0&y=0'
Content type 'text/html; charset=utf-8' length unknown
opened URL
.......... .......... .......... .........
downloaded 39Kb
> x = readLines('quote.html')
```

To get a feel for what we’re looking for, notice that the words “Last Trade:” appear before the current quote. Let’s look at the line containing this string:

```r
> grep('Last Trade:',x)
45
> nchar(x[45])
[1] 3587
```

Since there are over 3500 characters in the line, we don’t want to view it directly. Let’s use `gregexpr` to narrow down the search:

```r
> gregexpr('Last Trade:',x[45])
[[1]]
[1] 3125
attr(,"match.length")
[1] 11
```

This shows that the string “Last Trade:” starts at character 3125. We can use `substr` to see the relevant part of the line:

```r
> substring(x[45],3125,3220)
[1] "Last Trade:</th><td class=\"yfnc_tabledata1\"><big><b><span id=\"yfs_l10_aapl\">363.50</span></b></b"
```

There’s plenty of context – we want the part surrounded by `<big><b><span ...` and `</span>`. One easy way to grab that part is to use a tagged regular expression with `gsub`:

```r
> gsub('^.*<big><b><span [^>]*>([^<]*)</span>.*$','\\1',x[45])
[1] "363.50"
```

This suggests the following function:

```{code-cell} r
getquote = function(sym){
   baseurl = 'http://finance.yahoo.com/q?s='
   myurl = paste(baseurl,sym,'&x=0&y=0',sep='')
   x = readLines(myurl)
   q = gsub('^.*<big><b><span [^>]*>([^<]*)</span>.*$','\\1',grep('Last Trade:',x,value=TRUE))
   as.numeric(q)
}
```

As always, functions like this should be tested:

```r
> getquote('aapl')
[1] 196.19
> getquote('ibm')
[1] 123.21
> getquote('nok')
[1] 13.35
```

These functions provide only a single quote; a little exploration of the yahoo finance website shows that we can get CSV files with historical data by using a URL of the form:

```
http://ichart.finance.yahoo.com/table.csv?s=xxx
```

where `xxx` is the symbol of interest. Since it’s a comma-separated file, We can use `read.csv` to read the chart.

```{code-cell} r
gethistory = function(symbol)
   read.csv(paste('http://ichart.finance.yahoo.com/table.csv?s=',symbol,sep=''))
```

Here’s a simple test:

```r
> aapl = gethistory('aapl')
> head(aapl)
        Date   Open   High    Low  Close   Volume Adj.Close
1 2011-02-15 359.19 359.97 357.55 359.90 10126300    359.90
2 2011-02-14 356.79 359.48 356.71 359.18 11073100    359.18
3 2011-02-11 354.75 357.80 353.54 356.85 13114400    356.85
4 2011-02-10 357.39 360.00 348.00 354.54 33126100    354.54
5 2011-02-09 355.19 359.00 354.87 358.16 17222400    358.16
6 2011-02-08 353.68 355.52 352.15 355.20 13579500    355.20
```

Unfortunately, if we try to use the `Date` column in plots, it will not work properly, since R has stored it as a factor. The format of the date is the default for the `as.Date` function, so we can modify our function as follows:

:::{note} Editor's note
Since R 4.0.0 (2020), `read.csv` would store this column as character, not as a factor. The conversion with `as.Date` below works either way.
:::

```{code-cell} r
gethistory = function(symbol){
   data = read.csv(paste('http://ichart.finance.yahoo.com/table.csv?s=',symbol,sep=''))
   data$Date = as.Date(data$Date)
   data
}
```

Now, we can produce plots with no problems:

```r
> aapl = gethistory('aapl')
> plot(aapl$Date,aapl$Close,main='Closing price for AAPL',type='l')
```

The plot is shown below:

![](images/aapl.png)

## Writing a Function

```{code-cell} r
plothistory = function(symbol,what){
   match.arg(what,c('Open','High','Low','Close','Volume','Adj.Close'))
   data = gethistory(symbol)
   plot(data$Date,data[,what],main=paste(what,'price for ',symbol),type='l')
   invisible(data)
}
```

This function introduces several features of functions that we haven’t seen yet.

- The `match.arg` function lets us specify a list of acceptable values for a parameter being passed to a function, so that an error will occur if you use a non-existent variable:

  ```{code-cell} r
  :tag: raises-exception
  plothistory('aapl','Last')
  ```

- The `invisible` function prevents the returned value (`data` in this case) from being printed when the output of the function is not assigned, but also allows us to assign the output to a variable if we want to use it latter:

  ```r
  > plothistory('aapl','Close')
  ```

  will produce a plot without displaying the data to the screen, but

  ```r
  > aapl.close = plothistory('aapl','Close')
  ```

  will produce the plot, *and* store the data in `aapl.close`.

## Another Example

When using google, it’s sometimes inconvenient to have to click through all the pages. Let’s write a function that will return the web links from a google search. If you type a search time into google, for example a search for ’introduction to r”, you’ll notice that the address bar of your browser looks something like this:

```
http://www.google.com/search?q=introduction+to+r&ie=utf-8&oe=utf-8&aq=t&rls=com.ubuntu:en-US:unofficial&client=firefox-a
```

For our purposes, we only need the “`q=`” part of the search. For our current example, that would be the URL

```
http://www.google.com/search?q=introduction+to+r
```

Note that, since blanks aren’t allowed in URLs, plus signs are used in place of spaces. If we were to click on the “Next” link at the bottom of the page, the URL changes to something like

```
http://www.google.com/search?hl=en&safe=active&client=firefox-a&rls=com.ubuntu:en-US:unofficial&hs=xHq&q=introduction+to+r&start=10&sa=N
```

For our purposes, we only need to add the `&start=` argument to the web page. Since google displays 10 results per page, the second page will have `start=10`, the next page will have `start=20`, and so on. Let’s read in the first page of this search into R:

```r
z = readLines('http://www.google.com/search?q=introduction+to+r')
Warning message:
In readLines("http://www.google.com/search?q=introduction+to+r") :
  incomplete final line found on 'http://www.google.com/search?q=introduction+to+r'
```

As always, you can safely ignore the message about the incomplete final line.

Since we’re interested in the web links, we only want lines with ”`href=`” in them. Let’s check how many lines we’ve got, how long they are, and which ones contain the href string:

```r
> length(z)
[1] 17
> nchar(z)
 [1]   369   208   284    26   505    39 40605  1590   460   291   152   248
[13]   317   513   507     5     9
> grep('href=',z)
[1] 5 7 
```

It’s pretty clear that all of the links are on the seventh line.

Now we can construct a tagged regular expression to grab all the links.

```r
> hrefpat = 'href *= *"([^"]*)"'
> getexpr = function(s,g)substring(s,g,g+attr(g,'match.length')-1)
> gg = gregexpr(hrefpat,z[[7]])
> res = mapply(getexpr,z[[7]],gg)
> res = sub(hrefpat,'\\1',res)
> res[1:10]
 [1] "http://images.google.com/images?q=introduction+to+r&um=1&ie=UTF-8&sa=N&hl=en&tab=wi"                          
 [2] "http://video.google.com/videosearch?q=introduction+to+r&um=1&ie=UTF-8&sa=N&hl=en&tab=wv"                      
 [3] "http://maps.google.com/maps?q=introduction+to+r&um=1&ie=UTF-8&sa=N&hl=en&tab=wl"                              
 [4] "http://news.google.com/news?q=introduction+to+r&um=1&ie=UTF-8&sa=N&hl=en&tab=wn"                              
 [5] "http://www.google.com/products?q=introduction+to+r&um=1&ie=UTF-8&sa=N&hl=en&tab=wf"                           
 [6] "http://mail.google.com/mail/?hl=en&tab=wm"                                                                    
 [7] "http://www.google.com/intl/en/options/"                                                                       
 [8] "/preferences?hl=en"                                                                                           
 [9] "https://www.google.com/accounts/Login?hl=en&continue=http://www.google.com/search%3Fq%3Dintroduction%2Bto%2Br"
[10] "http://www.google.com/webhp?hl=en"                    
```

We don’t want the internal (google) links – we want external links which will begin with “`http://`”. Let’s extract all the external links, and then eliminate the ones that just go back to google:

```r
> refs = res[grep('^https?:',res)]
> refs = refs[-grep('google.com/',refs)]
> refs[1:3]
 [1] "http://cran.r-project.org/doc/manuals/R-intro.pdf"                                                                                                                   
 [2] "http://74.125.155.132/search?q=cache:d4-KmcWVA-oJ:cran.r-project.org/doc/manuals/R-intro.pdf+introduction+to+r&cd=1&hl=en&ct=clnk&gl=us&ie=UTF-8"                    
 [3] "http://74.125.155.132/search?q=cache:d4-KmcWVA-oJ:cran.r-project.org/doc/manuals/R-intro.pdf+introduction+to+r&amp;cd=1&amp;hl=en&amp;ct=clnk&amp;gl=us&amp;ie=UTF-8"
```

If you’re familiar with google, you may recognize these as the links to google’s cached results. We can easily eliminate them:

```r
> refs = refs[-grep('cache:',refs)]
> length(refs)
[1] 10
```

We can test these same steps with some of the other pages from this query:

```r
> z = readLines('http://www.google.com/search?q=introduction+to+r&start=10')
Warning message:
In readLines("http://www.google.com/search?q=introduction+to+r&start=10") :
  incomplete final line found on 'http://www.google.com/search?q=introduction+to+r&start=10'
> hrefpat = 'href *= *"([^"]*)"'
> getexpr = function(s,g)substring(s,g,g+attr(g,'match.length')-1)
> gg = gregexpr(hrefpat,z[[7]])
> res = mapply(getexpr,z[[7]],gg)
Error in substring(s, g, g + attr(g, "match.length") - 1) : 
  invalid multibyte string at '<93>GNU S'
```

Unfortunately, there seems to be a problem. Fortunately, it’s easy to fix. What the message is telling us is that there’s a character in one of the results that doesn’t make sense in the language (English) that we’re using. We can solve this by typing:

```r
> Sys.setlocale('LC_ALL','C')
> res = mapply(getexpr,z[[7]],gg)
```

Since we no longer get the error, we can continue

```r
> res = sub(hrefpat,'\\1',res)
> refs = res[grep('^https?:',res)]
> refs = refs[-grep('google.com/',refs)]
> refs = refs[-grep('cache:',refs)]
> length(refs)
[1] 10
```

Once again, it found all ten links. This obviously suggests a function:

```{code-cell} r
googlerefs = function(term,pg=0){
  getexpr = function(s,g)substring(s,g,g+attr(g,'match.length')-1)
  qurl = paste('http://www.google.com/search?q=',term,sep='')
  if(pg > 0)qurl = paste(qurl,'&start=',pg * 10,sep='')
  qurl = gsub(' ','+',qurl)
  z = readLines(qurl)
  hrefpat = 'href *= *"([^"]*)"'
  wh = grep(hrefpat,z)[2]
  gg = gregexpr(hrefpat,z[[wh]])
  res = mapply(getexpr,z[[wh]],gg)
  res = sub(hrefpat,'\\1',res)
  refs = res[grep('^https?:',res)]
  refs = refs[-grep('google.com/|cache:',refs)]
  names(refs) = NULL
  refs[!is.na(refs)]
}
```

Now suppose that we want to retreive the links for the first ten pages of query results:

```r
> links = sapply(0:9,function(pg)googlerefs('introduction to r',pg))
> links = unlist(links)
> head(links)
[1] "http://cran.r-project.org/doc/manuals/R-intro.pdf"             
[2] "http://cran.r-project.org/manuals.html"                        
[3] "http://www.biostat.wisc.edu/~kbroman/Rintro/"                  
[4] "http://faculty.washington.edu/tlumley/Rcourse/"                
[5] "http://www.stat.cmu.edu/~larry/all-of-statistics/=R/Rintro.pdf"
[6] "http://www.stat.berkeley.edu/~spector/R.pdf"                   
```

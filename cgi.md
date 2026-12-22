---
title: CGI Programming with R
---

## Web Servers

We’re all familiar with the use of a webserver - we type an address or click on a link, and then the page we want appears in our browser. But what actually happens when we type in a web address? Web servers are simply programs that listen for requests on a particular port (port 80 by default), and then send out information to the connection that requested it. Such a two-way connection is known as a socket. To see what really happens when a request is sent to a webserver, we can write an R program that creates a socket on an unused port, and then try to access that port through a web browser. Then we can have our program simply send back whatever it received in order to see what’s really going on. The program is surprisingly simple:

```r
webecho = function(){
    xx = make.socket('localhost',port=1888,server=TRUE)
    on.exit(close.socket(xx))
    stuff = read.socket(xx,maxlen=1024)
    write.socket(xx,stuff)
}
```

The function opens a socket to port 1888, reads whatever gets sent to it, and then sends it right back to the same place as the request came from, so it can be displayed in a browser. The call to `on.exit` makes sure that the socket is closed after the communication takes place. To run the program so that it will be able to respond to requests, we place it in a loop:

```r
> while(1)webecho()
```

(If you run the program on a UNIX system, you’ll have to quit your R session (with control-`\`) to stop it; on a Windows system you may be prompted to quit your R session when you try to exit.)

Now let’s type the following address into a browser:

```text
http://localhost:1888/something
```

Here’s what appears in the browser:

```text
GET /something HTTP/1.1
Host: localhost:1888
User-Agent: Mozilla/5.0 (X11; U; Linux x86_64; en-US; rv:1.7.12) Gecko/20051010 Galeon/1.3.21 (Debian package 1.3.21-6ubuntu3) (Ubuntu package 1.0.7)
Accept: text/xml,application/xml,application/xhtml+xml,text/html;q=0.9,text/plain;q=0.8,image/png,*/*;q=0.5
Accept-Language: en
Accept-Encoding: gzip,deflate
Accept-Charset: ISO-8859-1,utf-8;q=0.7,*;q=0.7
Keep-Alive: 300
Connection: keep-alive
```

:::{note} Editor's note
Current browsers do not display this reply, because `webecho` sends it without the status line
and header that HTTP requires. It works if the last line of the function is replaced with

```r
write.socket(xx,paste0("HTTP/1.1 200 OK\r\nContent-Type: text/plain\r\n\r\n",stuff))
```

`webecho` also accepts connections from other computers, not only from your own, so do not leave
it running.
:::

The output consists of the actual request (the line with the `GET`), and a series of headers. This is all the information that is transmitted from the browser to the webserver when a request is made for a particular page. Once a webserver receives a request like this, it returns the page that the user requested (as specified in the `GET` directive). If that page contains images, documents or additional programs, they would be sent to the browser through the same mechanism.

This is fine for ordinary, static pages, but what about the case where we accept input from the user? This would be the case when data is entered into a field, or checkboxes are checked on a page, and then a button is clicked to send the information from the browser to the web server. Web pages that accept information are known as forms. There are two mechanisms that can be used to send information from a web browser to a webserver; GET (which is the default, if you don’t explicitly state a method) and POST. (We’ll look at their differences shortly.) For example, the HTML that would be used on a web page to accept a text field and use the GET method to send the information would look like this:

```html
<form action='http://localhost:1888' method=GET>
<input type=text name=myvar><br>
<input type=submit value='GET'>
</form>
</html>
```

Notice the `action=` specification in the form tag; this specifies the program which will be executed once the information is sent from the browser to the web server. The `name=` specification, which must always be present in an HTML that will accept information from a user, defines the name of a CGI variable. CGI stands for “Common Gateway Interface”, and is a catch-all term for any program which is executed by a web server in response to a request from a browser.

Here’s how this html would display in a browser:

![](images/form1.png)

What happens if we enter something in the field, and click on the button? Let’s put the words “hello, world” in the field and see:

![](images/form2.png)

First, notice that the address has changed, reflecting the address given in the `action=` specification. Additionally, some text has been added to the end of the displayed URL, and we can see that this same text was sent to the web server as part of the `GET` specification.

The extra text that’s in the URL and the `GET` specification is said to be urlencoded; non-alphanumeric characters (like the comma) are replaced with a percent sign followed by the two-digit hexadecimal representation of the character, and spaces are replaced with plus signs. (A complete list of the encodings can be found at <http://www.w3schools.com/tags/ref_urlencode.asp>).

This method of transfering information has its limitations. First of all, it’s obvious that it won’t work for things like files, because there’s just not enough room in a URL to accomodate files of arbitrary length. Secondly, it may not be prudent to display the information that you’re transfering in the URL where it can easily be seen. An alternative to `GET` is known as `POST`. Let’s see how it differs from `GET` by creating a form identical to the first one, but with the method specified as `POST`. The html looks like this:

```html
<form action='http://localhost:1888' method=post>
<input type=text name=myvar><br>
<input type=submit value='POST'>
</form>
```

Here’s how it displays in the browser:

![](images/form3.png)

Once again, we’ll enter “hello, world”, and click on the button:

![](images/form4.png)

Notice that the URL no longer has any information about the CGI variables; the urlencoded string with the values now appears after the header information that the web browser sent. (Remember that for protocols like HTTP, a single completely blank line indicates the end of the headers.) Since the information in the form is not placed in the URL, this should allow us to upload local files to a CGI program. Here’s the HTML code for a form that will upload a file:

```html
<form action='http://localhost:1888' method=post enctype="multipart/form-data">
<input type=file name='myfile'>
<input type=submit value='POST'>
</form>
```

Here it is displayed in a browser:

![](images/form5.png)

The `Browse...` button is generated automatically when `type=file` is specified for an input element. For file uploading, the method must be set to `post`; using `get` just won’t work. Now I’ll fill out the form with the name of the file that holds the source for the `webecho` function that we’ve been using to see how it gets transfered.

![](images/form6.png)

The file is sent (after the headers) in a form very similar to an email attachment. One big difference is that, if the file to be transmitted is a non-text file (like an image or document), no encoding needs to be done – the HTTP protocol utilizes all 8 bits of each byte. You may have noticed the `enctype="multipart/form-data"` specification in the previous form. This is what causes the web browser to send it’s data in the “attachment” style, and is required when you’re uploading a file. If you specify it in a normal form, it will send the CGI variable information in a similar fashion. With a form like this:

```html
<form action='http://localhost:1888' method=post enctype="multipart/form-data">
<input type=text name=myvar><br>
<input type=submit value='POST'>
</form>
```

entering “hello, world” results in the following:

```text
POST / HTTP/1.1
Host: localhost:1888
User-Agent: Mozilla/5.0 (X11; U; Linux x86_64; en-US; rv:1.7.12) Gecko/20051010 Firefox/1.0.7 StumbleUpon/1.9993 (Ubuntu package 1.0.7)
Accept: text/xml,application/xml,application/xhtml+xml,text/html;q=0.9,text/plain;q=0.8,image/png,*/*;q=0.5
Accept-Language: en-us,en;q=0.5
Accept-Encoding: gzip,deflate
Accept-Charset: ISO-8859-1,utf-8;q=0.7,*;q=0.7
Keep-Alive: 300
Connection: keep-alive
Content-Type: multipart/form-data; boundary=---------------------------14394547745218385925125258
Content-Length: 178

-----------------------------14394547745218385925125258
Content-Disposition: form-data; name="myvar"

hello, world
-----------------------------14394547745218385925125258--
```

Note that in this case, there was no urlencoding of the variable’s value.

## CGI Scripting

Before continuing, it’s worth making note of some very practical details that you’ll have to consider before beginning a project that uses CGI scripting. The programs which a web server will execute in response to a request need to be in specially designated directories, or the web server will treat them as ordinary documents, not programs. In general, access to such directories will be limited, both for financial and security reasons. In addition, a program which requires large amounts of computer resources may make it difficult for others who use the server to get anything done.

When you are writing CGI programs, it’s very important to avoid allowing users manipulate any input which might find its way outside of the web server’s slightly protected environment. What this means is that programs that call operating system programs, (for example calls to `system` in R), should generally be avoided.

Now that we’ve seen what’s going on behind the scenes, we can start to look at the facilities in R that will allow us to write CGI scripts. The `CGIwithR` library provides a “wrapper” script that sets up an environment in which R can run. The most important function of the `CGIwithR` library is to gather all the information that the web browser has sent to the web server (regardless of how it was sent to the browser) and to make it easily available inside of R. The `CGIwithR` library takes all of the CGI variables (defined in the forms that a user has responded to), and places them in a list called `formData`, which can be manipulated like any other list in R. Note that the library resolves all issues regarding which method (get or post) was used in the form that generated the variables, and that the `formData` list is the only object you need to look at to get the values of the CGI variables defined in the form.

:::{note} Editor's note
`CGIwithR` has been removed from CRAN, so `install.packages` will not find it. The programs in
the rest of this chapter need it.
:::

Once your program has received the information from a user’s web browser, any printing statements that you make in your program will be directed back to the browser. This means that you need to follow the rules of HTML when you are displaying results, not the ordinary rules that would apply for an regular R session. The `cat` function is very useful in this regard, because it displays exactly what you tell it to, without any element numbering or formatting. If you know the basics of HTML, you may prefer to simply use `cat` to generate most or all of the HTML your CGI script creates. (There is a library called `R2HTML` that automates the “HTML-ization” of R objects, and you may want to study it on your own, but we won’t be using it here.) Here are some ideas for generating appropriate output in CGI programs written with R.

- The `CGIwithR` library provides a few helper functions that make generating useful HTML much easier:

  - `HTMLheader` - This function, called with no arguments, prints the appropriate information at the beginning of your output so that all browsers will realize that they’re receiving HTML. It’s recommended that you call this function before you produce any output in an CGI script.

  - `tag` and `untag` - These functions accept unquoted arguments and produce either the opening or closing tag required for most HTML constructs. For example, a large title line can be specified in HTML by beginning with `<h1>` and ending with `</h1>`. You could generate a title using `tag` and `untag` as follows:

    ```r
    tag(h1)
    cat('Here's my title')
    untag(h1)
    ```

    :::{note} Editor's note
    The apostrophe ends the string early, so this gives a syntax error. Use double quotes:
    `cat("Here's my title")`.
    :::

  - `br` - To indicate a line break in HTML, the `<br>` tag must be used; HTML pays no attention to newline characters. The `br` function will print such a tag, so it can be inserted into your CGI program wherever you want to insert line breaks. An optional argument (defaulting to 1) tells `br` how many lines you want inserted.

- The HTML `<pre>` tag specifies that you don’t want the browser that displays the output to perform any formatting. Suppose you want your CGI program to display the results of the summary function for a variable `x` in a browser window just as it would appear in a command-line R session. You could use the following:

  ```r
  tag(pre)
  print(summary(x))
  untag(pre)
  ```

- The `<p>` tag is an alternative way of placing line breaks into your output.

## A First CGI program with R

As a simple way of getting started with CGI programming, let’s take the output from the first simple form that we created and see how the information gets translated from the CGI environment into the R environment. I’m assuming that your SCF account is `s133xx` and that you’ve followed the instructions at\
<http://www.stat.berkeley.edu/classes/s133/projects/tech/Cgiprogs.html> to prepare your account to use CGI scripting. Typically, you would put the page containing the html in your `public_html` directory. Suppose the following is placed in a file called `form1.html` in your `public_html` directory:

```html
<html>
<form action='cgi-bin/R.cgi/test1.cgi' method=get>
<input type=text name=myvar><br>
<input type=submit value='GET'>
</form>
</html>
```

Since file names in HTML are interpreted relative to the directory that the HTML resides in, we can refer to the CGI program relative to the `cgi-bin` directory. Notice that this will allow you to use the same form whether you’re running on the SCF network or through a tunnel. In addition to the `formData` list that holds the values of the CGI variables, information is also passed to your CGI program through environmental variables. These variables can be accessed with the `Sys.getenv` function, but for our purposes here, we can use the `showEnvironmentVariables` function that’s part of the `CGIwithR` package. Here’s a simple program that will just print out some information about the `formData` list and the environmental variables that are transfered into the environment:

Here’s the `test1.cgi` program:

```r
HTMLheader()

cat('Class of formData=',class(formData),' Mode of formData=',mode(formData),'<br>')
cat('Names of formData=',names(formData),'<br>')

tag(pre)
print(formData)
untag(pre)

showEnvironmentVariables()

cat('</body></html>')
```

If we run the program (by pointing a browser at `http://springer/~s133xx/form1.html`, entering “hello, world” and pressing the button), here’s what the output looks like:

```text
Class of formData= list Mode of formData= list
Names of formData= myvar

$myvar
[1] "hello, world"

SERVER_SIGNATURE        Apache/2.0.54 (Ubuntu) Server at springer Port 80
R_INCLUDE_DIR           /usr/local/linux/R-2.2.1/include
HTTP_KEEP_ALIVE         300
HTTP_USER_AGENT         Mozilla/5.0 (X11; U; Linux x86_64; en-US; rv:1.7.12) Gecko/20051010 Galeon/1.3.21 (Debian package 1.3.21-6ubuntu3) (Ubuntu package 1.0.7)
SERVER_PORT             80
HTTP_HOST               springer
LD_LIBRARY_PATH         /usr/local/linux/R-2.2.1/lib:/usr/local/lib64:/usr/lib/gcc/x86_64-linux-gnu/3.4.5:/usr/X11R6/lib:/server/linux/j2sdk1.4.2_04/jre/lib/i386/client:/server/linux/j2sdk1.4.2_04/jre/lib/i386
DOCUMENT_ROOT           /mirror/data/pub/html/classes/s133
HTTP_ACCEPT_CHARSET     ISO-8859-1,utf-8;q=0.7,*;q=0.7
SCRIPT_FILENAME         /class/u/s133/s133xx/public_html/cgi-bin/R.cgi
REQUEST_URI             /~s133xx/cgi-bin/R.cgi/test1.cgi?myvar=hello%2C+world
SCRIPT_NAME             /~s133xx/cgi-bin/R.cgi
R_GSCMD                 /usr/bin/gs
HTTP_CONNECTION         keep-alive
PATH_INFO               /test1.cgi
REMOTE_PORT             48242
PATH                    /usr/local/bin:/usr/bin:/bin
R_LIBS  
PWD                     /class/u/s133/s133xx/public_html/cgi-bin
SERVER_ADMIN            webmaster@localhost
R_SHARE_DIR             /usr/local/linux/R-2.2.1/share
LANG    
HTTP_ACCEPT_LANGUAGE    en
PATH_TRANSLATED         /class/u/s133/s133xx/public_html/cgi-bin/test1.cgi
HTTP_REFERER            http://springer/~s133xx/form1.html
HTTP_ACCEPT             text/xml,application/xml,application/xhtml+xml,text/html;q=0.9,text/plain;q=0.8,image/png,*/*;q=0.5
REMOTE_ADDR             128.32.135.22
SHLVL                   1
SERVER_NAME             springer
FORM_DATA               myvar=hello%2C+world
SERVER_SOFTWARE         Apache/2.0.54 (Ubuntu)
QUERY_STRING            myvar=hello%2C+world
SERVER_ADDR             128.32.135.22
GATEWAY_INTERFACE       CGI/1.1
R_HOME                  /usr/local/linux/R-2.2.1
SERVER_PROTOCOL         HTTP/1.1
HTTP_ACCEPT_ENCODING    gzip,deflate
R_DOC_DIR               /usr/local/linux/R-2.2.1/doc
REQUEST_METHOD          GET
R_SESSION_TMPDIR        /tmp/RtmpPPrmxy
R_PLATFORM              x86_64-unknown-linux-gnu
R_PAPERSIZE             letter
R_PRINTCMD              lpr
R_LATEXCMD              /usr/bin/latex
R_DVIPSCMD              /usr/bin/dvips
R_MAKEINDEXCMD          /usr/bin/makeindex
R_RD4DVI                ae
R_RD4PDF                times,hyper
R_UNZIPCMD              /usr/bin/unzip
R_ZIPCMD                /usr/bin/zip
R_BROWSER               /usr/bin/firefox
EDITOR                  vi
PAGER                   /usr/bin/less
R_PDFVIEWER             /usr/local/linux/bin/acroread
AWK                     gawk
EGREP                   grep -E
MAKE                    make
PERL                    /usr/bin/perl
TAR                     tar
LN_S                    ln -s
R_USE_AQUA_SUBDIRS      no 
```

You may have noticed that the URL we used for the `action=` specification makes it look like `R.cgi` is a directory, not a file. What happens is that the `R.cgi` program gets invoked by the web server, and it examines the `PATH_INFO` variable to find the name of your script (`test1.cgi` in this case.) It then loads up the `formData` list and calls your program.

If you examine the information that our simple web echoing program displayed, you’ll see that each of the headers that were passed to the program have been transfered to environmental variables with a prefix of `HTTP_`. Although you most likely won’t need them, you can examine the list of environmental variables to find information that you might want to use in your CGI programs and then access the information by using `Sys.getenv`.

The most important thing to notice is that the `myvar` CGI variable, defined in the input field of the HTML form, is available inside your R program, in unencoded form, in the element with the name `myvar`. This is the mechanism by which all the CGI variables are transfered into the R environment.

## Data

The `R.cgi` script calls your R program in such a way that it doesn’t automatically load any data into the R environment. So if you want to have data available to your CGI program, you’ll need to explicitly get the data into R’s environment. For reasons of efficiency, your program should always use the `load` function to load a previously saved binary version of the data you need. The most convenient place to store these objects is right in the `cgi-bin` directory from which your program will execute.

Suppose we wish to create a CGI program that will accept the name of one of the variables from the `wine` data frame, and then display a summary of the data. Before you plan to run the script, the `wine` data should be saved in a simple R session that’s started after you’ve changed your working directory to be your cgi-bin directory. The command to do this is

```r
save(wine,file='wine.rda')
```

Next, we can create a form, which would be saved in the `public_html` directory. Here’s a simple example, which we’ll save in the file `wine.html`:

```html
<html><body>
<h1>Summary for Wine Variables</h1>
<form action='cgi-bin/R.cgi/dowine.cgi'>
Enter the name of the variable:  
<input type=text name=winevar><br>
<center>
<input type=submit value='Run'>
</center>
</form>
</body></html>
```

The `dowine.cgi` program would look like this:

```r
load('wine.rda')

HTMLheader()

winevar = formData$winevar
tag(h1)
cat('Summary for wine$',winevar,sep='')
untag(h1)
tag(h2)
tag(pre)
print(summary(wine[[winevar]]))
untag(pre)
untag(h2)
cat('</body></html>')
```

Here’s the form:

![](images/wine1.png)

Here’s the result of submitting the form:

![](images/wine2.png)

## Combo Forms

Of course, having the user remember the name of the variable they’re interested in isn’t a very user-friendly strategy, but the thought of manually preparing a form that lists all the variables isn’t very appealing either. The problem can be solved by having the CGI program generate the form the first time it’s called, and then processing the form when it’s submitted back to the web server. If we call the CGI program directly (not through a form submission), the `formData` list will be empty, and we can use that condition to tell whether we need to generate the form or respond to it. Since R will be generating the form, it’s very easy to have it provide a choice for each variable. For this example, let’s use a drop down menu that will display the names of each variable. Here’s a program that will both generate the form and respond to it:

```r
if(length(formData) == 0){
    HTMLheader()
    tag(h1)
    cat('Summary for Wine Variables')
    untag(h1)
    cat("<form action='dowine1.cgi'>")
    cat("Choose the variable:")
    cat("<select name='winevar'>")
    load("wine.rda")
    sapply(names(wine),function(x)cat("<option value='",x,"'>",x,"<br>\n",sep=''))
    cat("</select>")
    cat('<input type="submit" value="Run">')
    cat("</form></body></html>")
} else {
   load('wine.rda')
   HTMLheader()
   winevar = formData$winevar
   tag(h1)
   cat('Summary for wine$',winevar,sep='')
   untag(h1)
   tag(h2)
   tag(pre)
   print(summary(wine[[winevar]]))
   untag(pre)
   untag(h2)
   untag(h2)
   cat('</body></html>')
}
```

One very important thing to notice if you use this approach – the `action=` argument should specify only the name of the program, without the usual `R.cgi/`; since R is already calling your program, it thinks it’s in the `R.cgi` “directory”.

Here’s the result of calling the program directly:

![](images/wine4.png)

and here’s the result after making a choice:

![](images/wine5.png)

## Graphs

Certainly one of the most useful functions of CGI scripting with R is to display graphics generated by R, based on a user’s choices as specified on a web form. This would provide a simple way to allow people unfamiliar with R to produce attractive graphs; if a means is provided for data input, and enough options are provided through checkboxes, drop-down menus, radiobuttons, etc, a complete web-based graphing solution could be developed.

To properly create and display graphics with a CGI program, it’s necessary to understand the difference between the internal paths (which your R program will see) and the external paths (which are the addresses typed into the browser’s address field.) For example, the way the class webserver is configured, the directory into which you would put HTML pages is (once again assuming your SCF id is s133xx):

```text
/class/u/s133/s133xx/public_html/
```

This directory provides a convenient place to place graphics generated by your scripts. To the outside world, this directory would be indicated as:

```text
http://springer/~s133xx/
```

or

```text
http://localhost:8080/~s133xx/
```

So as far as the webserver is concerned (i.e. the way the outside world would find your files through a URL), the directory is known as

```text
/~s133xx/
```

To create graphics from your CGI script, you first create a variable called `graphDir` and set it equal to the full internal name of the directory into which you’ll write your graphs. In our example it would be `/class/u/s133/s133xx/public_html/`. Then use the `webPNG` function, specifying the name (without any leading directories) that you want to use for your graph. In order to generate the appropriate HTML so that your image will be displayed, you can use the `img` function of the `CGIwithR` library. This function takes two arguments. The first is the name of the graphic you produced via `webPNG`, and the second is called `graphURLroot`, and should be set to the “outside” view of your `public_html` directory, namely `/~s133xx/`. (Note the trailing slashes in both the `graphDir` and `graphURLroot`; they are required.)

To illustrate, let’s create a simple CGI program that will generate some random data and create a conditioning plot containing histograms.

```r
library(lattice)
HTMLheader()
x = data.frame(z = rnorm(1000), g = factor(sample(1:5,size=1000,replace=TRUE)))
graphDir='/class/u/s133/s133xx/public_html/'
cat("Now I'm going to plot some histograms:<br>")
webPNG(file='hist.png')
histogram(~z|g,data=x)
invisible(dev.off())
img(src='hist.png',graphURLroot='/~s133xx/')
cat("</body></html>")
```

The size of the plot can be controlled by passing `width=` and `height=` arguments to `webPNG`; the units for these arguments are pixels.

If you are using lattice graphics and your plot does not appear, try passing the call to the lattice function to the `print` function.

Notice the call to `dev.off`; without it, your graph may not be properly terminated, and only some (or possibly none) of the graph will be displayed.

## Hidden Variables

Suppose we have a web page that displays a choice of data frames for possible further analysis. Once a data frame is chosen, another page could display the variables that are available from that data frame, and a choice of plots could be provided. Remember that each time our CGI program is called, a new R process begins. So how can we “remember” the data set name in between invocations of our program? The answer is to use hidden variables. Any time you create an HTML form, you can create as many hidden variables as you need to store information that needs to be available in the next step of processing. These hidden variables are exactly like any other CGI variable, but there is no visible sign of the variable on the form that is displayed in the user’s browser. To create a hidden variable, use code like the following:

```html
<input type="hidden" name="varname" value="the value">
```

Here’s an implementation of a program that looks in the current directory for any files with an extension of `.rda`, provides a drop down menu of data set names, then allows a choice of variables, and finally produces the requested plot:

```r
HTMLheader()
if(length(formData) == 0){
    datasources = list.files('.',pattern='\\.rda$')
    datasources = sub('\\.rda$','',datasources)
    cat('<form action="doplot.cgi">')
    cat('<select name=dataset>\n')
    sapply(datasources,function(x)cat('<option value="',x,'">',x,'</option>\n'))
    cat('</select>\n')
    cat('<center><button type="submit">Run</button></center></form>')
} else if('dataset' %in% names(formData)){
    dataset = formData$dataset
    dataset = gsub(' ','',dataset)
    load(paste(dataset,'.rda',sep=''))
    cat('<form action="doplot.cgi">\n')
    cat('<p>X-variable:<br>\n')
    sapply(names(get(dataset)),function(i)
                 cat('<input type="radio" name="xvar" value="',i,'">',i,'<br>\n'))
    cat('<p>Y-variable:<br>\n')
    sapply(names(get(dataset)),function(i)
                 cat('<input type="radio" name="yvar" value="',i,'">',i ,'<br>\n'))
    cat('<input type="hidden" name="set" value="',dataset,'">\n')
    cat('<center><button type="submit">Run</button></center></form>')
    cat('</form>')
} else{
    dataset = gsub(' ','',formData$set)
    load(paste(dataset,'.rda',sep=''))
    xvar=gsub(' ','',formData$xvar)
    yvar=gsub(' ','',formData$yvar)
    graphDir = '/home/spector/public_html/'
    webPNG(file='theplot.png',graphDir=graphDir)
    thedata = get(dataset)
    plot(thedata[[xvar]],thedata[[yvar]],xlab=xvar,ylab=yvar)
    img(src='theplot.png',graphURLroot='/~spector/')
    invisible(dev.off())
    }
cat('</body></html>')
```

This program has three sections: the first displays the initial form showing the data frame names (invoked when no `formData` is available); the second displays the variable choices (invoked when a `dataframe` variable is specified), and the third, which is invoked when `formData` is available, but the `dataset` variable is not defined.

:::{note} Editor's note
The variable that the text calls `dataframe` is `dataset` in the program.

Do not use this program on a public web server. It passes whatever the visitor sends to `load`,
and puts it into the page, without checking it.
:::

## Outgoing HTTP Headers

We’ve already seen that when a web browser makes a request to a web server, it sends a series of headers before the actual content (if any). The web server also sends headers to the browser, but up until now we’ve let the `R.cgi` wrapper script take care of that detail for us. In most cases, the only header that needs to be sent to a browser is one that informs the browser that we’re sending it HTML (as opposed to, say an image or other binary file). That header looks like this:

```text
Content-type: text/html
```

and it would be followed by a completely blank line to signal the end of the headers. The `R.cgi` script examines what you’re about to send to the web browser, and, if it doesn’t find the “Content-type” line, it inserts it before it sends your output to the browser. Thus, if you do insert that line, you are taking responsibility for the outgoing headers, and, if desired, you can add additional ones.

Just about the only header line that you might consider adding is one that specifies the value of a cookie to the browser. Cookies are small pieces of text, associated with a particular website, that are stored by a browser, and sent to web servers if they match the domain and possibly the path of the URL that initially set them. There are two types of cookies: session cookies, which expire when a particular browser session is ended and the browser is shut down, and persistent cookies, that are stored in a text file on the computer on which the browser is running, and will expire at a date specified in the header that defined the cookie. For this example, we’ll create a session cookie, and then access it through a different script. If every web transaction had a form associated with it, we could use hidden CGI variables to do much of the work that cookies do, but, since they’re stored on the user’s computer, they are more reliable, and don’t require any special programming. Here’s an example of a script that sets a cookie:

```r
if(length(formData) == 0){
   HTMLheader()
   cat("What is your name?")
   cat('<form action="setcookie.cgi">\n')
   cat('<input type="entry" name="name"><br>\n')
   cat('<button type="submit">Run</button>\n')

} else if('name' %in% names(formData)){
    name = formData$name
    cat("Content-type: text/html\nSet-Cookie: thename=",name,
                      "; path=/~s133xx/\n\n",sep='')
    cat("Hello there, ",name)
}

cat('</body></html>')
```

Since everyone in class is sharing the same webserver, I’ve added a `path=` specification to the cookie header. For this class, it probably is a good idea to prevent people from getting cookies set by other programs. Note the two newlines at the end of the header line – these are essentially to make sure that the browser understands that the headers are done and the content is following. If you want to create persistent headers, you need to add an `expires=` specification to the `Set-cookie` header. The format of the expiration time must be followed precisely; in particular, the parts of the date much be separated by dashes, and the only allowable time zone is `GMT`. Here’s an example of a header containing a variable, path and expiration date:

```text
Set-Cookie: thename=Somebody; path=/~s133xx/; expires=Monday, 09-May-10 00:00:00 GMT
```

Now let’s look at a program that will retrieve an already set cookie. When a browser recognizes a domain/path/time combination for which it has an active cookie, it sends it back to the webserver in a `Cookie:` header, not as a CGI variable. The format of the cookie is `name=value`, similar to the format in which CGI variables are transmitted. This means that we’ll need to use `Sys.getenv` to access the environmental variable called `HTTP_COOKIE`.

```r
HTMLheader()
cookie = Sys.getenv('HTTP_COOKIE')
name = gsub('^ *thename=(.*)$','\\1',cookie)
cat('Welcome back, ',name)
cat('</body></html>')
```

Notice that you can only access the cookies in a CGI program, not in ordinary HTML, but you don’t need any form elements to get the cookie.

## Creating Pretty Output

Since the output created by CGI programs is interpreted by the browser as HTML, we can use any HTML commands by simply having our program generate the necessary HTML statements. One simple way of organizing output in HTML is the HTML table. A table begins with the string `<table>`, and ends with `</table>`. Each row of the table begins with `<tr>`, and ends with `</tr>`; each element within a row begins with `<td>` and ends with `</td>`. To specify headings, the `th` tag can be used in place of `td`. This suggests the following function to produce one row of an HTML table:

```r
makerow = function(x,tag='td'){
   st = paste('<',tag,'>',sep='')
   end= paste('</',tag,'>',sep='')
   cat(paste(paste('<tr>',st,sep=''),
             paste(x,collapse=paste(end,st,sep='')),
             paste(end,'</tr>',sep='')),"\n")
}
```

To print an entire data frame, we can first print the names as a header line, then use apply to print the body of the data frame:

```r
dftable = function(df){
   cat('<table border=1>')
   makerow(names(df),tag='th') 
   apply(df,1,makerow)
   cat('</table>')
}
```

An example of using these functions will be presented in the next section.

## File Upload

We’ve already seen that that an `input` element with `type=file` will create an entry field and browse button to allow a user to specify a file for upload. In the following program, we’ll create such a field to allow a user to specify a local comma-separated file which will then be read into R, and displayed as a table. File upload using the `CGIwithR` library simply places the content of the uploaded file into a character string in the `formData` list corresponding to the name of the CGI variable specified in the HTML form. To treat this character string as a file, we can use the `textConnection` function.

The following program will upload a comma-separated file, which will then be read by `read.csv`, and displayed using the `dftable` function from the previous section:

```r
HTMLheader()
if(length(formData) == 0){
   cat('<form action="readcsv.cgi" method=post enctype="multipart/form-data">\n')
   cat('<input type=file name=thefile><br>')
   cat('<input type=submit value="Upload">')
   cat('</form>')
} else{
   makerow = function(x,tag='td'){
       st = paste('<',tag,'>',sep='')
       end= paste('</',tag,'>',sep='')
       cat(paste(paste('<tr>',st,sep=''),
                 paste(x,collapse=paste(end,st,sep='')),
                 paste(end,'</tr>',sep='')),"\n")
   }
   dftable = function(df){
       cat('<table border=1>')
       makerow(names(df),tag='th')
       apply(df,1,makerow)
       cat('</table>')
   }
  txtcon = textConnection(formData$thefile)
  df = read.csv(txtcon)
  dftable(df)
}
cat('</body></html>')
```

## Debugging CGI Programs

The first step in debugging an R program is to make sure that there are no obvious syntax errors. This can be done easily by changing directories to the location of your CGI programs, running R and using the `source` command to execute your program. If you see any syntax errors, they should be corrected before attempting to run your program through the web server. You can simulate input from a form by creating a list called `formData` and loading appropriate elements into named values in that list.

When a program is run as a CGI program through a webserver, the program’s standard error, which contains error messages, is normally routed to the webserver’s error logs. Unless you are the owner of the webserver, these logs are usually not readable. To redirect error messages to your browser (which represents the standard output stream of a CGI program), you can use the following command inside your CGI program:

```r
sink(file=stdout(),type='message')
```

Remember that the error messages will not be displayed using HTML, so they may be difficult to read.

If simulating your web data through an artificially constructed `formData` list is not sufficient to resolve problems in getting your program to run properly through the webserver, you can have a form generate the formData list, and save it to a file; then when you are testing the program offline, you can load that copy of `formData`, giving you an interactive session with the same data as would be generated by the web page.

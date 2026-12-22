---
title: SQL examples
kernelspec:
  name: xsqlite
  display_name: SQLite
---

The queries for [](databases.md). They run here, in SQLite, and each one is shown on that page.

```{code-cell} sql
:tag: remove-cell
%LOAD data/albums.db r
```

```{code-cell} sql
:label: sql-join
:class: sql-result
SELECT Artist.name, Album.title FROM Artist, Album
WHERE Artist.aid = Album.aid;
```

```{code-cell} sql
:label: sql-join-as
:class: sql-result
SELECT ar.name AS Artist, al.title AS 'Album Name'
       FROM Artist AS ar, Album AS al
       WHERE ar.aid = al.aid LIMIT 200,10;
```

```{code-cell} sql
:label: sql-inner-join
:class: sql-result
SELECT ar.name AS Artist, al.title AS 'Album Name'
         FROM Artist AS ar inner join  Album AS al
         using(aid) limit 200,10;
```

```{code-cell} sql
:label: sql-natural-join
:class: sql-result
SELECT ar.name AS Artist, al.title AS 'Album Name'
         FROM Artist AS ar natural join  Album AS al limit 200,10;
```

```{code-cell} sql
:label: sql-count
:class: sql-result
SELECT COUNT(*) from Track;
```

```{code-cell} sql
:label: sql-count-where
:class: sql-result
SELECT COUNT(*) from Track WHERE length > 1000;
```

```{code-cell} sql
:label: sql-max
:class: sql-result
SELECT MAX(length) from Track;
```

```{code-cell} sql
:label: sql-max-title
:class: sql-result
SELECT title,length FROM Track WHERE length = (SELECT max(length) FROM Track);
```

```{code-cell} sql
:label: sql-max-album
:class: sql-result
SELECT tr.title,al.title,ar.name,tr.length
   FROM Track as tr, Album as al, Artist as ar
   WHERE tr.alid = al.alid and tr.aid = al.aid and ar.aid = al.aid
   AND length = (SELECT max(length) FROM Track);
```

```{code-cell} sql
:label: sql-albums-per-artist
:class: sql-result
SELECT aid,count(aid) FROM Album GROUP BY aid limit 100;
```

```{code-cell} sql
:label: sql-album-counts
:class: sql-result
SELECT ct,count(ct) FROM
     (SELECT aid,count(aid) AS ct FROM Album GROUP BY aid)
     GROUP by ct ORDER by ct;
```

```{code-cell} sql
:label: sql-album-counts-alias
:class: sql-result
SELECT ct,count(ct) FROM
      (SELECT aid,count(aid) AS ct FROM Album GROUP BY aid) AS x
      GROUP by ct ORDER by ct;
```

```{code-cell} sql
:label: sql-total-time
:class: sql-result
SELECT alid,SUM(length) AS TotalTime FROM Track GROUP BY alid limit 50;
```

```{code-cell} sql
:label: sql-total-time-names
:class: sql-result
SELECT ar.name,al.title,SUM(tr.length) AS TotalTime
    FROM Track as tr, Artist as ar,Album as al
    WHERE ar.aid = al.aid AND al.alid = tr.alid
    GROUP BY tr.alid
    ORDER by TotalTime DESC limit 100;
```

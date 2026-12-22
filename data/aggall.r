aggall = function(df,grp){
    numcols = sapply(df,class) %in% c('integer','numeric')
    result = aggregate(df[,numcols],df[grp],mean)
    counts = as.data.frame(table(df[grp]))
    names(counts)[1] = grp
    merge(counts,result,sort=FALSE)
}

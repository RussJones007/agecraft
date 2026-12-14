# Fresh R process per variant/block, executed in ABBA order by acceptance.sh.
args <- commandArgs(TRUE)
.libPaths(c(args[2],.libPaths()))
library(agecraft)
source("benchmarks/benchmark_helpers.R")
set.seed(20261214)
f <- benchmark_fixture(1000000L,22)
rows <- list()
add <- function(name,n,scenario,fun) rows[[length(rows)+1L]] <<- benchmark_measure(args[1],name,n,22,scenario,fun,20L)
for(policy in c("allow","warn")) {
 options(agecraft.classify.unmatched=policy)
 add("categorize",1e6,policy,function() categorize_age(f$ages,by=f$scheme))
}
f <- benchmark_fixture(100000L,22)
for(u in c("day","week","year","month")) for(o in c("age","numeric")) add(paste(u,o,sep="_"),1e5,"Date_scalar",function() calculate_age(f$births,f$reference,u,o))
add("fused",1e5,"calendar",function() categorize_age_from_dates(f$births,f$reference,by=f$scheme))
write.csv(do.call(rbind,rows),paste0("benchmarks/elapsed_and_classification/results/acceptance_",args[1],"_",args[3],".csv"),row.names=FALSE)

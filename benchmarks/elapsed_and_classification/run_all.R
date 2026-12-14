# Run from repository root: Rscript benchmarks/elapsed_and_classification/run_all.R baseline|optimized [library]
args <- commandArgs(TRUE)
phase <- if (length(args)) args[1] else "optimized"
if (length(args) > 1) .libPaths(c(args[2], .libPaths()))
library(agecraft)
source("benchmarks/benchmark_helpers.R")
root <- "benchmarks/elapsed_and_classification"
options(agecraft.classify.unmatched = "allow")
set.seed(20261214)
out <- file.path(root, "results", paste0(phase, ".csv"))
rows <- if (file.exists(out)) read.csv(out) else data.frame()
measure <- function(operation, n, k, scenario, fun) {
  key <- paste(operation, n, k, scenario)
  if (nrow(rows) && key %in% with(rows, paste(operation,n,k,scenario))) return(invisible(NULL))
  message(phase, ": ", key)
  row <- benchmark_measure(phase, operation, n, k, scenario, fun, if(n >= 1e7) 5L else 15L)
  row$observations_per_second <- n / row$median_seconds
  rows <<- rbind(rows, row)
  write.csv(rows, out, row.names = FALSE)
}
for (n in c(100L,1000L,10000L,100000L,1000000L,10000000L)) {
  f <- benchmark_fixture(n, 22L)
  for (u in c("second","minute","hour","day","week")) {
    for (o in c("numeric","age","units")) {
      measure(paste("calculate",u,o,sep="_"),n,0,"Date_scalar",function() calculate_age(f$births,f$reference,u,o))
    }
  }
  for (scenario in if(n >= 1e7) "equal" else c("equal","sorted","repeated","boundaries","unequal","gaps","overlap")) {
    g <- benchmark_fixture(n,22L,if(scenario %in% c("repeated","boundaries")) "equal" else scenario)
    if(scenario == "repeated") g$ages <- age(rep(c(0,5,18,65,NA),length.out=n),"year")
    if(scenario == "boundaries") g$ages <- age(rep(c(0,5,5-.Machine$double.eps*4,5+.Machine$double.eps*4,110,NA),length.out=n),"year")
    measure("categorize",n,22,scenario,function() categorize_age(g$ages,by=g$scheme,multiple="first"))
  }
  if(n <= 1e6) {
    for(k in c(3L,5L,11L,111L,1000L)) {
      g <- benchmark_fixture(n,k)
      measure("categorize_k",n,k,"equal",function() categorize_age(g$ages,by=g$scheme))
    }
    refs <- f$reference - sample.int(30L,n,TRUE)
    starts <- as.POSIXct(f$births, tz="America/Chicago")
    ends <- as.POSIXct(refs,tz="America/Chicago")
    for(u in c("day","week")) {
      measure(paste0("calculate_",u,"_numeric"),n,0,"Date_vector",function() calculate_age(f$births,refs,u,"numeric"))
      measure(paste0("calculate_",u,"_numeric"),n,0,"POSIXct_vector",function() calculate_age(starts,ends,u,"numeric"))
    }
    if(n == 1e5) {
      for(u in c("year","month")) for(o in c("age","numeric")) measure(paste("calendar",u,o,sep="_"),n,0,"equal",function() calculate_age(f$births,f$reference,u,o))
      measure("fused",n,22,"equal",function() categorize_age_from_dates(f$births,f$reference,by=f$scheme))
      measure("conversion",n,0,"day_hour",function() as_age(age(f$values,"day"),unit="hour"))
      measure("construction_age",n,0,"equal",function() age(f$values,"year"))
      labs <- as.character(categorize_age(f$ages,by=f$scheme))
      measure("construction_group",n,22,"equal",function() age_group(labs,f$groups))
      measure("validate_scheme",n,22,"equal",function() validate_age_scheme(f$scheme))
      measure("classification_conversion",n,22,"year_month",function() categorize_age(as_age(f$ages,unit="month",allow_approx=TRUE),by=f$scheme,allow_approx=TRUE))
    }
  }
}
writeLines(c(capture.output(sessionInfo()),capture.output(system("uname -a",intern=TRUE)),capture.output(system("git rev-parse HEAD",intern=TRUE))),file.path(root,"results",paste0(phase,"_environment.txt")))

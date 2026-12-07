suppressPackageStartupMessages({library(dplyr);library(jsonlite)})
# Usage: Rscript export_chart_data.R PROJECT_ROOT OUTPUT_JSON
args <- commandArgs(trailingOnly=TRUE)
root <- if (length(args)>=1) args[1] else "."
output <- if (length(args)>=2) args[2] else "chart_data.json"
s <- readRDS(file.path(root,"derived/statistical_summaries.rds"))
r <- readRDS(file.path(root,"derived/regression.rds"))
d <- s$complete_condition
conditions <- expand.grid(cp_dose=c("D1","D2"),cp_time=c(24,48,72)) |> arrange(cp_time,cp_dose)
distributions <- lapply(seq_len(nrow(conditions)), function(i) {
  x <- d$cell_score[d$cp_time==conditions$cp_time[i] & d$cp_dose==conditions$cp_dose[i]]
  q <- unname(quantile(x,c(.25,.5,.75),type=7))
  iqr <- q[3]-q[1]
  w <- range(x[x>=q[1]-1.5*iqr & x<=q[3]+1.5*iqr])
  list(label=paste0(conditions$cp_time[i],"h ",conditions$cp_dose[i]),
       cp_time=conditions$cp_time[i],cp_dose=conditions$cp_dose[i],values=unname(x),
       box=list(q1=q[1],median=q[2],q3=q[3],lower=w[1],upper=w[2]),
       outliers=unname(x[x<w[1] | x>w[2]]))
})
test <- r$predictions |> filter(model==r$metrics$model[2])
result <- list(
  metadata=list(n_drugs=length(s$complete_drugs),n_conditions=nrow(d),test_drugs=r$metrics$test_drugs[1],
                test_conditions=r$metrics$test_conditions[1],bootstrap=2000,
                quartile_method="R quantile(type=7), used by ggplot2 boxplot"),
  distributions=distributions,cohort=s$cohort_summary,dose_effects=s$dose_effects,
  association=list(points=s$drug_averages,line=s$association$line,correlations=s$association$correlations),
  validation=list(points=test,metrics=s$validation$metrics,improvement=s$validation$improvement)
)
write_json(result,output,auto_unbox=TRUE,digits=15,pretty=FALSE)
cat("Saved exact native chart data; complete conditions:",nrow(d),"drug means:",nrow(s$drug_averages),"test predictions:",nrow(test),"\n")

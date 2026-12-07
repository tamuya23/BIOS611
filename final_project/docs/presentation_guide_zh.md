# MoA Final Project：展示讲稿与答辩准备

这份说明配合 `presentation/content.json` 和英文演示稿使用。GitHub 按当前安排最后处理，这里没有仓库链接占位符。

## 展示时长和使用方式

课程材料尚未说明个人展示时长。下面按 **8 页主幻灯片加 2 页备用页**准备，完整稿约 800 个英文词，排练目标约 6–8 分钟。表中的时间是排练建议，不是老师规定。另附约 4–5 分钟的压缩路线，确认正式时长后再选。

正式讲的时候先解释一个图的横轴、纵轴和统计单位，再指出一个主要结果。不要逐字念图下注释，也不用把所有小数都读出来。数字一般保留两到三位即可。

| 页码 | 内容 | 完整稿建议 | 压缩稿建议 |
| --- | --- | --- | --- |
| 1 | Dose, Duration, and Cellular Response | 40 秒 | 25 秒 |
| 2 | Repeated measurements stay together | 75 秒 | 40 秒 |
| 3 | The negative tail pulls the mean downward | 65 秒 | 35 秒 |
| 4 | D2 has higher mean cell scores at each time | 65 秒 | 35 秒 |
| 5 | Larger gene departures accompany lower cell scores | 60 秒 | 35 秒 |
| 6 | Gene information lowers error on unseen drugs | 80 秒 | 50 秒 |
| 7 | Main findings and next steps | 50 秒 | 30 秒 |
| 8 | The report is generated from the project files | 40 秒 | 25 秒 |

完整表定时合计 **7 分 55 秒**；压缩稿合计 **4 分 35 秒**。备用页只在提问时使用，不计入主讲时间。

## 先把分数和样本单位弄清楚

原始表的一行是一次测量记录，同一种药物会有多行。计算时，先使用同时间、同剂量类别的 vehicle 对照来标准化每个特征，再对每条记录计算两个分数，最后平均同药物、同时间、同剂量的重复记录。

| 名称 | 计算方式 | 口头解释 |
| --- | --- | --- |
| Cell score | 100 个标准化细胞特征的平均值 | 0 是对照平均值，负数表示处理后的细胞特征总体低于对照。这个数不能换算成存活百分比。 |
| Gene score | 772 个标准化基因特征的 RMS，即平方、平均、开根号 | 描述基因表达整体偏离对照的程度。只看大小，不保留上调/下调方向。对照噪声参考约为 1。 |

D1 和 D2 是数据中的剂量类别名称。当前文件不提供实际浓度或明确的大小顺序。展示时直接使用 D1、D2 即可。

图 1–3 使用同一批 3,084 种完整药物。预测分析使用全部 3,288 种合格处理药物已有的条件，再按药物划分训练与测试。

## 幻灯片与报告的画法

演示稿中的图表保留可编辑性。第 3 页使用箱线图的中央放大和完整范围两个面板，报告在同一分析上另有小提琴密度层。第 5 页用两条边界线画回归均值的置信区间，报告把相同上下界之间画成阴影。数据和区间没有改变，讲稿按幻灯片的实际画法编写。

## 逐页英文讲稿和中文理解

### 第 1 页：Dose, Duration, and Cellular Response

**English script**

I used the Kaggle Mechanisms of Action dataset to study how cells respond to drug treatment. My project asks two questions. First, how do cell scores differ across the recorded dose and time groups? Second, does gene expression help predict cell scores for drugs that were not used to train the model? The files contain about twenty-four thousand measurement records and three thousand two hundred eighty-eight treated drugs.

**中文理解和讲图顺序**

开场只讲清楚数据和两个问题。研究对象是实验中的药物处理记录，不是病人的临床治疗结果。MoA 是数据集名称；本项目没有把机制标签分类作为研究目标。

**压缩英文稿**

I used the Kaggle MoA data to ask how cell scores differ by dose and time, and whether gene expression improves prediction for unseen drugs. The data include 23,814 records and 3,288 treated drugs.

**对应依据：** `report.Rmd`；`derived/audit.csv`；https://www.kaggle.com/competitions/lish-moa/data

### 第 2 页：Repeated measurements stay together

**English script**

The main preparation issue was repeated measurement. I found no missing entries or duplicate signature IDs, but the number of measurements per drug ranged from one to seven hundred eighteen. I standardized each feature using vehicle controls from the same time and dose group. The cell score is the mean of one hundred standardized cell features. Zero is the control average. The gene score summarizes the size of changes across seven hundred seventy-two gene features using root mean square. I calculated these scores for each record, then averaged repeated records within each condition. For the first three figures, I kept the same 3,084 drugs measured in all six conditions. D1 and D2 are the recorded categories. Their actual concentrations are unavailable.

**中文理解和讲图顺序**

这一页最重要的是“单位是药物，而不是把每一行都当成独立药物”。先标准化每个特征，再在每条原始记录上算两个分数，最后在同药、同时间、同剂量内平均。细胞分数 0 对应对照平均值，不能换算成存活百分比。基因 RMS 描述变化大小，对照本身有噪声，所以参考值约为 1。没有缺失单元格不等于每一种药都有完整六个条件。

**压缩英文稿**

I standardized the features against matching vehicle controls and averaged repeated records within each drug and condition. The cell score averages 100 standardized cell features, with control reference zero. The gene score measures the overall size of expression changes. Figures one to three use the same 3,084 drugs with all six conditions. D1 and D2 are categories with unknown concentrations.

**对应依据：** `scripts/01_prepare.R`；`scripts/06_statistical_summaries.R`；`derived/audit.csv`；`derived/cohort_summary.csv`

### 第 3 页：The negative tail pulls the mean downward

**English script**

The first figure compares the distributions. Time is on the horizontal axis, and cell score is on the vertical axis. Blue is D1 and orange is D2. The boxes show the middle half of the drugs, and the line inside each box is the median. Most scores lie in a fairly narrow range, so the left panel enlarges that range. The right panel keeps the complete range. D1 has a noticeable negative tail. At seventy-two hours, its mean is minus point seven one, but its median is minus point one four. That difference shows why the average alone does not describe a typical drug very well.

**中文理解和讲图顺序**

讲图顺序：横轴时间，纵轴细胞分数，蓝 D1、橙 D2，再指出箱内中位数和长尾。PPT 使用可编辑箱线图，报告在同一分析上另外叠加了小提琴密度层。左图为了看清主要分布而放大，右图保留完整范围；所有数值仍参加统计计算。重点数字是 72 h D1 的均值 −0.71 和中位数 −0.14，相差较大表示少数很低的值把均值向下拉。不要把“更低”直接说成“药效更好”。

**压缩英文稿**

Here the same drugs appear in all six groups. The left panel enlarges the central range and the right panel shows the full range. D1 has a longer negative tail. At seventy-two hours, the mean is minus point seven one while the median is minus point one four. A small group of strong negative responses pulls down the average.

**对应依据：** `figures/figure1_cell_distributions.png`；`derived/cohort_summary.csv`

### 第 4 页：D2 has higher mean cell scores at each time

**English script**

I then compared D1 and D2 within the same drug at the same time. The left panel shows the mean scores over time. The right panel directly shows D2 minus D1. The mean differences are point five two, point three seven, and point four zero at twenty-four, forty-eight, and seventy-two hours. All three intervals are above zero. I obtained these intervals by resampling whole drugs two thousand times, keeping their six conditions together. They describe uncertainty in the mean difference. They do not show the spread of individual drug responses. The time pattern is also not a steady decrease: the average falls by forty-eight hours and changes less afterward.

**中文理解和讲图顺序**

先明确右图差值方向是 D2 减 D1。三条区间都在 0 的右侧，支持 D2 的平均处理后细胞分数更高。每次 bootstrap 抽的是整种药，六个条件一起保留。CI 的宽度是平均差估计的不确定性，不能说有 95% 的药物在里面。D1/D2 浓度顺序未知，所以不能把图解释成某个剂量浓度的临床疗效比较。

**压缩英文稿**

This is a paired comparison. I subtract D1 from D2 for each drug at each time. The mean differences are point five two, point three seven, and point four zero, and all three intervals are above zero. The intervals come from resampling whole drugs. They describe uncertainty in the average difference.

**对应依据：** `figures/figure2_paired_effects.png`；`derived/dose_effects.csv`；`scripts/06_statistical_summaries.R`

### 第 5 页：Larger gene departures accompany lower cell scores

**English script**

For this plot, each point is one drug averaged across the same six conditions. The horizontal axis measures the size of gene-expression departure, and the vertical axis is average cell score. Drugs farther to the right generally have lower cell scores. Pearson's correlation is minus point eight eight, while Spearman's rank correlation is minus point four seven. This difference suggests that the large-response tail has considerable influence on the linear relationship. The two interval boundaries describe uncertainty in the fitted mean line. Individual drugs vary much more widely. This plot shows an association between measured responses. It does not establish that the expression changes caused the cell-score changes.

**中文理解和讲图顺序**

一个点是一种药的六条件平均，解决重复条件被当作独立点的问题。横轴越右，基因整体偏离对照越大；纵轴越低，平均细胞分数越低。Pearson 使用数值大小，Spearman 使用排名，两者差异提示尾部响应和非均匀关系值得注意。PPT 的两条区间边界线对应平均回归线的点态置信区间；报告把相同上下界之间画成阴影。它们都不是新药物的预测范围。

**压缩英文稿**

Each point now represents one drug averaged over six conditions. Larger gene-expression departures tend to accompany lower cell scores. Pearson correlation is minus point eight eight, but rank correlation is minus point four seven. The large-response tail matters. This is a descriptive association, so I evaluated prediction separately.

**对应依据：** `figures/figure3_gene_cell_association.png`；`derived/association_correlations.csv`；`scripts/06_statistical_summaries.R`

### 第 6 页：Gene information lowers error on unseen drugs

**English script**

I fit two linear regression models. Both use time, dose, and their interaction. The second also uses the gene score. I split by drug ID, with 2,630 drugs for training and 658 for testing. All measurements from a drug stayed in one set, and each drug had equal total weight. In the left panel, points closer to the diagonal have better predictions. Adding the gene score reduced test RMSE from one point two zero six to point seven six six, about thirty-six and a half percent. The paired confidence interval for the reduction is point two eight eight to point five nine eight. About sixty-nine percent of test drugs also had lower mean absolute error. Some strong responses remain poorly predicted. This model requires measured gene expression.

**中文理解和讲图顺序**

模型 1 是时间、剂量及交互，模型 2 在相同结构上增加基因分数。按 drug ID 做 80/20 划分，不能按原始记录随机拆。左图看实测值与预测值是否靠近对角线；右图 RMSE 越小越好。36.5% 指 RMSE 的相对降低幅度。69.3% 指单个药物平均绝对误差下降的药物比例。置信区间只重抽测试药物，固定已经拟合的两个模型和当前划分。

**压缩英文稿**

The two models use time, dose, and their interaction, and the second adds gene score. I held out entire drugs: 2,630 for training and 658 for testing. Adding gene score reduced test RMSE from one point two zero six to point seven six six, a thirty-six point five percent reduction. The paired interval for the reduction is above zero. About sixty-nine percent of test drugs had smaller average absolute errors, although some strong responses remain difficult to predict.

**对应依据：** `figures/figure4_model_validation.png`；`derived/model_uncertainty.csv`；`derived/prediction_gain.csv`；`scripts/04_regression.R`

### 第 7 页：Main findings and next steps

**English script**

My main finding is that D2 has a higher average cell score than D1 at each time, but individual drugs have a much wider range of responses. The gene summary also adds information beyond time and dose when predicting unseen drugs. The interpretation is limited by the processed features and the lack of concentrations and batch information. Averaging one hundred cell features can hide cell-line differences. My next steps would be to examine specific cell lines and repeat the training and test split to assess how stable the prediction gain is.

**中文理解和讲图顺序**

收尾不要把结论夸大成临床疗效。先回答剂量类别差异，再回答基因分数是否帮助预测。未来方向要具体：按细胞系分析，以及多次重新划分并重新拟合模型。本次误差区间还没有覆盖重新训练导致的全部不确定性。

**压缩英文稿**

The dose-category difference is clear in the means, while the distributions show substantial drug-to-drug variation. Gene information improves prediction. Next, I would examine particular cell lines and repeat the train/test split. Concentrations and batch information remain important limitations.

**对应依据：** `report.Rmd`；`derived/cohort_summary.csv`；`derived/prediction_gain.csv`；https://github.com/LISHarvard/moa_challenge

### 第 8 页：The report is generated from the project files

**English script**

The repository includes the data-download script, analysis scripts, figures, report source, Dockerfile, and Makefile. Running make report dot pdf downloads and checks the inputs and builds the analysis and report. Make check verifies key outputs. A clean native build reproduced all six result tables exactly. Docker configuration is included, but I have not yet verified execution inside the container. The README documents the reproduction commands. Thank you.

**中文理解和讲图顺序**

讲清楚可复现流程和实际完成的验证范围。可以展示 make report.pdf 和 make check；make report.html 也仍然支持。不必现场重新下载完整数据。当前确认的是干净副本的本地 R 重建；除非后续确实运行 Docker 验证成功，否则保留“容器实测尚未完成”的说明。GitHub 链接等最终上传后再添加。

**压缩英文稿**

The Makefile rebuilds the analysis and report from checked input files. A clean native build reproduced the result tables. The repository includes Docker configuration and reproduction instructions, with container verification still pending. Thank you.

**对应依据：** `Makefile`；`README.md`；`scripts/download_data.py`；`docs/validation.md`；`Dockerfile`

### 备用页 9 页：Dataset structure and sample counts

**English script**

One row in the original feature table is a measurement signature, not a patient or a unique drug. The drug-ID file lets me recognize repeated measurements. No entries are missing within the input tables, but some drugs do not appear in every dose and time combination. That is why the complete cohort contains fewer drugs. The MoA-label file describes the dataset, but those labels are not the outcomes predicted in this analysis.

**中文理解和讲图顺序**

备用页用于解释样本量为什么变化。23,814 是原始测量记录数，3,288 是处理药物数，18,989 是药物×时间×剂量汇总行数，3,084 是六个条件齐全的药物数。不要把这些数字都叫样本量而不说明单位。

**对应依据：** `derived/audit.csv`；`derived/data_dictionary.csv`；`scripts/06_statistical_summaries.R`

### 备用页 10 页：Model and uncertainty details

**English script**

The star in the model formula includes the main effects and their interaction. I treat time as categorical, so I do not require a straight time trend. Each condition receives weight one divided by the number of observed conditions for its drug. This gives every drug the same total weight. For the test-error comparison, each bootstrap sample selects the same test drugs for both models. The models stay fixed, so these intervals measure uncertainty from test-drug sampling. This was one held-out split rather than cross-validation.

**中文理解和讲图顺序**

备用方法页。time*dose 包括时间主效应、剂量主效应和交互。权重是同一药物每个已观察条件 1/n，让药物总权重为 1。测试 RMSE 的重抽样先保留每药物的全部条件误差，同一抽样索引同时用于两个模型；不能把这个过程叫“重新训练 2,000 次”或“完整交叉验证”。

**对应依据：** `scripts/04_regression.R`；`scripts/06_statistical_summaries.R`；`config/analysis.json`

## 4–5 分钟压缩路线

仍然保留全部四张结果图。减少背景和重复的方法解释，不删掉统计单位、测试集划分和主要限制。`presentation/content.json` 的每页 `short_spoken_script` 保存了可直接练习的压缩英文稿。

| 页码 | 保留什么 | 可以省略什么 |
| --- | --- | --- |
| 1 | 两个研究问题和数据规模 | 对数据集名称的额外背景 |
| 2 | 两个分数的含义、重复记录先平均、3,084 种完整药物 | 重复测量最小值和最大值 |
| 3 | 箱体与长尾、72 h D1 的均值和中位数 | 所有组逐一描述 |
| 4 | D2−D1 方向、三个平均差、CI 按药物抽样 | 重复解释图 1 的分布形状 |
| 5 | 一点一药物、负相关、Pearson 与 Spearman 的差异 | 逐个朗读相关系数区间上下限 |
| 6 | 按药物划分、RMSE 从 1.206 到 0.766、误差改善 | 同时朗读 MAE、R² 以及全部区间数值 |
| 7 | 结论和两个具体后续分析 | 重复四张图的所有数字 |
| 8 | Make 重建方式和实际验证范围 | 现场安装软件或完整下载数据 |

如果老师给的时间更短，优先压缩开场和结尾，让每张主要结果图至少有一句明确解释。

## 老师可能追问的 15 个问题

### 1. What does one observation represent?

**English answer**

A raw row is a measurement signature. I first average repeated signatures within a drug, time, and dose. Figures one and two compare those drug-condition summaries. Figure three averages all six conditions to give one point per complete drug. The prediction models use drug-condition rows but split and weight them by drug.

**中文提示**

先区分原始记录、药物条件行、药物三个层次。回答时先说老师指的是哪张图或哪一步。drug_id 是重复测量分组单位，sig_id 是单条测量的 ID。

### 2. Why are there 3,084 drugs in some figures and 3,288 in the models?

**English answer**

The first three figures use only drugs measured in all six combinations, so the set of drugs stays the same across conditions. The models can use the conditions available for all 3,288 treated drugs. No missing entries in the CSV does not mean that every drug was measured in every condition.

**中文提示**

204 种药缺少至少一个条件，因此没有进入完整条件的描述性队列。它们已有的记录仍可用于建模。不能把“缺少条件行”和“单元格为 NA”混为一谈。

### 3. Is D2 a higher dose, and do higher cell scores mean a better treatment?

**English answer**

The files identify dose categories as D1 and D2 but do not give concentrations. I therefore describe differences between the recorded categories. The cell outcome is an average of processed laboratory features. It does not measure clinical benefit, and the analysis cannot select a treatment for patients.

**中文提示**

只说类别差异和实验评分。不要自行给 D1、D2 加“低剂量/高剂量”含义，也不要把评分高低直接称为更有效、更安全或更适合治疗。

### 4. How are the two scores defined, and why is the gene reference near one?

**English answer**

I standardize each feature using the mean and standard deviation of matching vehicle controls. The cell score averages 100 standardized cell values. The gene score is the square root of the mean squared standardized values across 772 genes. Controls still vary around zero, so their squared values have a positive average and the RMS noise reference is about one.

**中文提示**

RMS 的顺序是平方、平均、开根号。每条记录先算分数，然后再平均重复记录。基因分数是变化幅度，不保留上调/下调的方向。细胞分数也不是百分比。

### 5. Why summarize the features instead of predicting the MoA labels?

**English answer**

I chose a small exploratory question about broad cellular responses. Two summaries make dose comparisons and a simple regression easier to interpret. This loses differences between individual genes and cell lines, which is why feature-specific analysis is a next step. I used the MoA labels to describe the dataset, not as prediction outcomes.

**中文提示**

承认汇总的取舍即可，不要把本项目说成 MoA 竞赛分类模型。206 个标签可以重叠；全零标签也不证明药物没有生物学作用。

### 6. Did you remove outliers to make the plots look better?

**English answer**

No observations were removed from the calculations for the central view. The distribution figure includes an enlarged central range and a full-range panel. All observations contribute to the boxplot statistics, paired means, and regression summaries for the chosen cohort.

**中文提示**

PPT 使用箱线图，报告额外叠加小提琴密度层。放大坐标轴与删掉数据是两回事。94.1% 的完整队列细胞分数落在 −2 到 1 之间，另一面板让尾部仍然可见。

### 7. Why did you bootstrap drugs rather than rows?

**English answer**

Measurements from the same drug are related. Sampling entire drugs preserves the pairing of their conditions. For the dose comparison, the same sampled drug contributes both D1 and D2. For model errors, the same sampled test drugs contribute errors for both fitted models.

**中文提示**

如果把每个条件行独立抽样，会破坏同一药物内的配对关系。所有区间用 2,000 次重抽样，并固定已经估计的 vehicle 标准化参考。

### 8. What does it mean that the difference intervals are above zero?

**English answer**

The pointwise bootstrap intervals support a positive mean D2-minus-D1 difference in this complete-drug cohort. They describe uncertainty in the average. They do not imply that every drug has a positive difference. The intervals are exploratory and were not adjusted for multiple comparisons.

**中文提示**

可指出三个时间点平均差约为 0.52、0.37、0.40。不是“95% 的药物都这样”，也不等于所有剂量类别差异都有因果解释。

### 9. Why are Pearson and Spearman correlations so different?

**English answer**

Pearson uses the numerical values and measures linear association. Spearman uses ranks and describes the consistency of ordering. The scatterplot has a dense central group and a long large-response tail. The stronger Pearson correlation suggests that large response values matter substantially. This comparison does not identify a causal mechanism.

**中文提示**

可以说提示尾部影响和关系不均匀，不能说仅凭两个相关系数就证明所有差异都由极端值造成。图 3 是药物间平均反应的关系，不是对同一种药改变基因分数的因果效应。

### 10. Why use linear regression, and what does the interaction mean?

**English answer**

It provides an interpretable baseline for checking whether the gene summary adds information beyond time and dose. The time-by-dose interaction lets the dose-category difference vary across the three times. Time is categorical, so the model does not require a straight time trend. The imperfect predictions suggest that this simple model does not capture every response pattern.

**中文提示**

不要把使用线性回归的理由说成“数据完全符合所有假设”。本项目侧重比较两个简单模型的留出预测表现，普通 lm 的系数 p 值没有作为推断依据。

### 11. How did you prevent information leakage between training and testing?

**English answer**

I split by drug ID before fitting the models. All conditions of a drug stay in one set, and the test drugs are not used to fit regression coefficients. I fixed the models in advance and did not tune them using test performance. The vehicle reference uses control observations rather than held-out treated outcomes.

**中文提示**

80/20 按药物划分，seed 611。2,630 种训练药物、658 种测试药物。该回答没有声称预测能在不做基因测量的情况下进行；gene score 是已经测量到的输入。

### 12. Why does every drug receive equal total weight?

**English answer**

Some drugs have more recorded conditions or repeated measurements. After averaging repeats, I give each condition weight one divided by that drug’s number of observed conditions. The weights sum to one for each drug. This keeps heavily measured drugs from dominating fitting or the error metrics.

**中文提示**

训练和评价均按药物等总权重。RMSE 等于先求每种测试药物的平均平方误差，再对药物等权平均，最后开根号。不是先算每药物 RMSE 再取平均。

### 13. How should I interpret the 36.5% improvement, R-squared, and 69.3%?

**English answer**

The 36.5 percent is the relative reduction in drug-weighted test RMSE, from 1.206 to 0.766. Test R-squared rises from 0.019 to 0.604 and compares squared error with variation around the weighted test mean. The 69.3 percent is the fraction of test drugs whose own mean absolute error is lower with gene information. These are different quantities.

**中文提示**

R² 不是分类准确率，不是“60.4% 的药物预测正确”。36.5% 也不是每一种药都提高这么多。RMSE 的改善量为 0.440，配对 95% 区间为 0.288 到 0.598。

### 14. Did you do cross-validation, and what uncertainty do the intervals include?

**English answer**

This analysis uses one held-out split, not cross-validation. For the confidence intervals on test-error metrics, I resample test drugs while holding the fitted models and split fixed. That measures test-drug sampling uncertainty. It does not include the variability from drawing new training sets, refitting the models, or re-estimating the vehicle reference. Repeated splits would be a useful next step.

**中文提示**

这里说的是预测误差指标的置信区间，不是单个药物的预测区间。图 3 的区间又是回归均值线的点态区间。三个“区间”对象要分清。

### 15. How can someone reproduce the results, and has Docker been tested?

**English answer**

The repository includes a pinned data-download script with checksums, separate analysis scripts, a Dockerfile, and a Makefile. Running make report dot pdf builds the PDF report; make report dot html is also supported. A clean native build downloaded the data and reproduced the six result tables. Docker configuration is provided, but container execution still needs to be verified. The README records the exact build commands and the validation scope.

**中文提示**

只讲实际完成的检查。当前不能说 Docker 已跑通，也不能说 GitHub 已上传。GitHub 按用户要求留到最后处理。正式演示前，如果确实完成 Docker 验证，再把这一回答和第 8 页同步更新。

## 可选的项目演示

当前课程材料没有明确要求现场运行代码。若要演示，可把它控制在 30–45 秒，提前打开报告、Makefile 和终端。

1. 打开已生成的 `report.pdf`，说明它由 `report.Rmd` 组装保存好的分析结果。
2. 展示 Makefile 中下载、数据整理、模型、统计汇总、作图和报告的独立目标。
3. 在项目根目录执行 `make report.pdf`。如果显示 up to date，解释这是 Make 复用已有结果的正常行为。
4. 如果要展示完整重建会执行的步骤，可使用下面的 dry run。它只显示命令，并不实际运行分析，因此不要把这一步说成重建验证。

```bash
make -n -B report.pdf
```

5. 真正的验证范围见 `docs/validation.md`。不要在课堂上临时改变环境、删除输出或依赖首次网络下载。完整重建适合在展示前完成。

## 排练时逐项自查

- 能用自己的话解释 cell score 的 0 和 gene RMS 的约 1。
- 知道前三张图里 3,084 和建模时 3,288 的区别。
- 能说明图 2 的配对方向是 D2 减 D1，以及为什么按药物重抽样。
- 能分别解释分布、均值置信区间、回归均值区间和预测误差区间。
- 说清楚一次留出划分与交叉验证的区别。
- 知道 R² 不是分类准确率，36.5% 是 RMSE 的相对降低。
- 不把实验评分解释成病人的疗效或存活概率。
- 只报告实际完成的 Docker 验证状态。

## 数据和课程来源

- [Kaggle MoA 数据说明](https://www.kaggle.com/competitions/lish-moa/data)
- [组织者提供的基因和细胞特征映射](https://github.com/LISHarvard/moa_challenge)
- [课程回归与分类章节](https://gitlab.com/vincent-toups/outer-planets/-/tree/main/13-regression-and-classification)
- [课程项目 rubric](https://gitlab.com/vincent-toups/outer-planets/-/blob/main/project/rubric.md)
- 所有本项目数值来自 `derived/cohort_summary.csv`、`derived/dose_effects.csv`、`derived/association_correlations.csv`、`derived/model_uncertainty.csv` 和 `derived/prediction_gain.csv`。

## 本讲义的可选重建方式

`presentation/render_guide.py` 将此说明和 `presentation/content.json` 排成双语排练讲义，并保留自包含的 `presentation/guide.html`。它是演示准备工具，不属于核心报告的 Docker/Make 生成目标。重建这份中文 PDF 需要 Pandoc、Python 的 WeasyPrint，以及可用的 Noto Sans CJK SC 字体；没有中文字体时请直接使用随项目提供的 PDF。四张图页的缩略图保存在 `presentation/guide_figures/`，用于对应实际幻灯片。

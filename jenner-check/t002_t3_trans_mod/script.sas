/* mock inputs for %T3_trans_mod from macro_rollrateplot_text.sas: observed loan performance plus two sets of predicted rollrates */
%let dataperiod=5;

data performance;
	length mba_stat lagstat $1;
	input runid period mba_stat $ lagstat $;
	datalines;
1 1 C 3
1 1 3 3
1 1 0 3
1 1 6 3
1 1 C 3
1 2 3 3
1 2 3 3
1 2 0 3
1 2 C 0
2 1 C 3
2 1 6 3
2 1 3 3
2 1 3 3
2 2 0 3
2 2 C 3
2 2 C 3
2 2 6 C
;
run;

data roll;
	input runid period s_3_p0 s_3_c s_3_3 s_3_6 s30 sum3ob;
	datalines;
1 1 0.10 0.40 0.30 0.20 120 100
1 2 0.12 0.38 0.30 0.20 130 100
2 1 0.08 0.45 0.27 0.20 110 100
2 2 0.09 0.43 0.28 0.20 115 100
;
run;

data rollnd;
	input runid period s_3_p0 s_3_c s_3_3 s_3_6 s30 sum3ob;
	datalines;
1 1 0.11 0.39 0.30 0.20 120 100
1 2 0.13 0.37 0.30 0.20 130 100
2 1 0.09 0.44 0.27 0.20 110 100
2 2 0.10 0.42 0.28 0.20 115 100
;
run;

/* ---- macro copied unchanged from macro_rollrateplot_text.sas ---- */
%macro T3_trans_mod(dir,dir1,groupby,plotby);

data tmp1;
set performance;
where mba_stat in('C','3','0','6') and lagstat= '3';
t30=mba_stat='0';
t33=mba_stat='3';
t3c=mba_stat='C';
t36=mba_stat='6';
run;
proc sql;
create table agg1 as
select mean(t30) as actual_30,
mean(t33) as actual_33,
mean(t3c) as actual_3c,
mean(t36) as actual_36,
runid
from tmp1
group by &groupby.;
quit;
run;
data tmp2b;
set roll(where=(period<=&dataperiod) rename=(s_3_p0=predicted_30 s_3_c=predicted_3c s_3_3=predicted_33
s_3_6=predicted_36));
predicted_30=predicted_30*s30 /sum3ob;
predicted_33=predicted_33*s30 /sum3ob;
predicted_3c=predicted_3c*s30 /sum3ob;
predicted_36=predicted_36*s30 /sum3ob;
run;
proc sql;
create table agg2 as
select sum(predicted_30) as dialed_30,
sum(predicted_33) as dialed_33,
sum(predicted_3c) as dialed_3c,
sum(predicted_36) as dialed_36,
runid
from tmp2b
group by &groupby.;
quit;
run;
data tmp2b;
set rollnd(where=(period<=&dataperiod) rename=(s_3_p0=predicted_30 s_3_c=predicted_3c s_3_3=predicted_33
s_3_6=predicted_36));
predicted_30=predicted_30*s30 /sum3ob;
predicted_33=predicted_33*s30 /sum3ob;
predicted_3c=predicted_3c*s30 /sum3ob;
predicted_36=predicted_36*s30 /sum3ob;
run;
proc sql;
create table agg3 as
select sum(predicted_30) as nodialed_30,
sum(predicted_33) as nodialed_33,
sum(predicted_3c) as nodialed_3c,
sum(predicted_36) as nodialed_36,
runid
from tmp2b
group by &groupby.;
quit;
run;

data &dir.agg3;
merge agg1 agg2 agg3;
run;
options orientation=landscape;
ods pdf file= "&dir1./trans3.pdf";
options orientation=landscape;
ods listing close;
ods printer close;
proc gplot data=&dir.agg3;
plot (actual_30 dialed_30 nodialed_30) * &plotby. / overlay legend=legend1
haxis= 1 to 5 by 1;
title '';
run;
proc gplot data=&dir.agg3;
plot (actual_3c dialed_3c nodialed_3c) * &plotby. / overlay legend=legend1
haxis= 1 to 5 by 1;
title '';
run;
proc gplot data=&dir.agg3;
plot (actual_33 dialed_33 nodialed_33) * &plotby. / overlay legend=legend1
haxis= 1 to 5 by 1;
title '';
run;
proc gplot data=&dir.agg3;
plot (actual_36 dialed_36 nodialed_36) * &plotby./ overlay legend=legend1
haxis= 1 to 5 by 1;
title '';
run;
ods pdf close;
ods listing;
data _null_;
set _null_;
run;

%mend;

/* ---- call ---- */
%T3_trans_mod(work.,.,runid,runid);

proc print data=agg3; run;

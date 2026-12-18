/* mock RM simulation output so the getfile macros from macro_getfile.sas can run in isolation */
options dlcreatedir;
%let maxpid=2;
%let dataperiod=3;
%let file=year2018;

libname simroot "./sim";
libname rr1 "./sim/year20181_RM#csv";
libname rr2 "./sim/year20182_RM#csv";

data _null_;
	file "./sim/year20181_RM#csv/Rollrate.csv";
	put "period,s_c_c,s_c_3,s_3_c";
	put "1,0.97,0.02,0.40";
	put "2,0.96,0.03,0.38";
	put "3,0.95,0.04,0.35";
	put "4,0.94,0.05,0.30";
	file "./sim/year20181_RM#csv/Trans.csv";
	put "pctl,period,scur,s30,s60";
	put "-1,1,900,50,20";
	put "-1,2,880,60,25";
	put "-1,3,860,70,30";
	put "-1,9,800,80,40";
	put "50,1,901,51,21";
	file "./sim/year20181_RM#csv/Balances.csv";
	put "count,balance";
	put "1000,250000";
run;

data _null_;
	file "./sim/year20182_RM#csv/Rollrate.csv";
	put "period,s_c_c,s_c_3,s_3_c";
	put "1,0.98,0.01,0.45";
	put "2,0.97,0.02,0.42";
	put "3,0.96,0.03,0.40";
	put "4,0.95,0.04,0.33";
	file "./sim/year20182_RM#csv/Trans.csv";
	put "pctl,period,scur,s30,s60";
	put "-1,1,910,45,15";
	put "-1,2,890,55,20";
	put "-1,3,870,65,25";
	put "-1,9,810,75,35";
	file "./sim/year20182_RM#csv/Balances.csv";
	put "count,balance";
	put "1000,260000";
run;

/* ---- macros below are copied unchanged from macro_getfile.sas ---- */
%macro names(name,maxname);

%do k=1 %to &maxname;
&name&k
%end;

%mend names;
%macro getfile_rollrate(dir,filename,name);
	%do i= 1 %to &maxpid;
		proc import datafile="&dir/&filename.&i._RM#csv/Rollrate.csv"
			out= &NAME.&i replace;
		run;

		data &name.&i;
			set &name.&i;
			runid=&i;
			if period<=&dataperiod.;
		run;
	%end;

	%macro names2(name,maxname);
		%do k=1 %to &maxname;
			&name&k
		%end;
	%mend names2;


	data &name.;
		set %names2(&NAME,&maxpid);
	run;

%mend;

/*************************************************************************************************/
%macro getfile_trans(dir,filename,NAME);
%do i= 1 %to &maxpid;
proc import datafile="&dir/&filename.&i._RM#csv/Trans.csv"
out= tmp&i replace;
run;

data &name.&i;
set tmp&i;
runid=&i;
where pctl=-1;
if period<=&dataperiod.;
run;

%end;

data &name.;
set %names(&NAME,&maxpid);
run;
%mend;

/*************************************************************************************************/
%macro getfile_balances(dir,filename);
%do i= 1 %to &maxpid;
proc import datafile="&dir/&filename.&i._RM#csv/Balances.csv"
out= bal replace;
run;
%end;
%mend;


/* ---- calls ---- */
%getfile_rollrate(./sim,&file,roll);
%getfile_trans(./sim,&file,trans);
%getfile_balances(./sim,&file);

proc print data=roll; run;
proc print data=trans; run;
proc print data=bal; run;

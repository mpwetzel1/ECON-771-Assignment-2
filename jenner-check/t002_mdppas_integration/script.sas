options mergenoby = error compress=binary ;
libname temp "%sysfunc(pathname(work))";

/* Mock inputs standing in for temp.MDPPAS_<year> and temp.puf_phyr (built by the earlier steps) */
data temp.MDPPAS_2012;
	input npi sex $ birth_dt :date9. spec_prim_1 $ spec_prim_1_name :$20. year pos_office pos_opd pos_asc pos_er perc_male;
	datalines;
1001 M 01JAN1960 01 Family 2012 80 10 10 5 0.5
1002 F 15MAR1970 11 Internal 2012 10 90 0 5 0.5
1003 M 20JUN1975 08 Cardio 2012 40 30 30 0 0.5
1004 F 05SEP1980 42 Therapist 2012 50 50 0 0 0.5
1005 M 11NOV1965 06 Surgery 2012 0 0 0 20 0.5
;
run;
data temp.MDPPAS_2013;
	input npi sex $ birth_dt :date9. spec_prim_1 $ spec_prim_1_name :$20. year pos_office pos_opd pos_asc pos_er perc_male;
	datalines;
1001 M 01JAN1960 01 Family 2013 10 85 5 5 0.5
1002 F 15MAR1970 11 Internal 2013 5 95 0 5 0.5
1003 M 20JUN1975 08 Cardio 2013 10 80 10 0 0.5
1004 F 05SEP1980 42 Therapist 2013 50 50 0 0 0.5
1006 F 02FEB1972 06 Surgery 2013 30 60 10 0 0.5
;
run;
data temp.puf_phyr;
	input npi $ year NPI_N Total_Allowed line_srvc_cnt;
	datalines;
1001 2012 1001 1200 40
1001 2013 1001 1500 45
1002 2012 1002 800 20
1002 2013 1002 900 25
1003 2012 1003 3000 70
1003 2013 1003 3100 75
1006 2013 1006 400 10
1007 2013 1007 100 5
;
run;

/* ---- original code from 01_Prep.sas, Question 2 ---- */
/* Define integration as:*/
/*	  INT = [(HOPD/(HOPD+OFFICE+ASC)>= 0.75] */
data all_mdppas (drop = pos: perc:)
	temp.excluded1 /* Physicians who are excluded due to having 0 share in office/op/asc */
	temp.always_integ; /* List of physicians who were already integrated in 2012 */
	set temp.MDPPAS_:;
	/* Drop therapists, PAs, NPs, LCSWs, Dentists */
	where spec_prim_1 not in ("42", "43", "50", "65", "67", "80", "89", "97", "C5"); 

	/* Calculate integration */
	OP_Ratio = pos_opd/(pos_office+pos_opd+pos_asc);
	if missing(OP_Ratio) then do;
		output temp.excluded1;
	end;
	if not missing(OP_Ratio) then do;
		Int = (OP_Ratio >= 0.75);
		output all_mdppas;
		if int = 1 and year = 2012 then output temp.always_integ;
	end;
run;

/* Prep to exclude physicians who were already integrated in 2012 */
proc sort data = all_mdppas;
	by npi year;
run;

proc sort data = temp.always_integ;
	by npi;
run;

/* Turn off compression because R doesn't like it */
options compress = no;

data temp.all_mdppas 
	temp.excluded2;
	merge all_mdppas (in=a drop = ) temp.always_integ (in=b keep = npi);
	by npi;


	if a and not b then output temp.all_mdppas;
		else if a and b then output temp.excluded2;
run;

options compress=binary;

/* Merge physician integration ratio with service counts */
proc sort data = temp.puf_phyr;
	by npi year;
run;

data temp.ppas_puf
	exclude_mismatch;
	merge temp.all_mdppas (in=a keep = npi sex birth_dt spec_prim_1 spec_prim_1_name year op_ratio int)
		temp.puf_phyr (in=b drop = npi rename = (npi_n = npi));
	by npi year;

	Age = intck("year", birth_dt, mdy(01, 01, year), "continuous");

	if a and b then output temp.ppas_puf;
		else output exclude_mismatch;
run;

/* Check that things make sense */
proc means data = temp.ppas_puf;
	var age ;
run;

proc freq data = temp.ppas_puf;
	table year;
run;

/* Print the results of the steps above */
proc print data = temp.ppas_puf; run;
proc print data = temp.excluded1; run;
proc print data = temp.excluded2; run;

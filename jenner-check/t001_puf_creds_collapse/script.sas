options mergenoby = error compress=binary ;
libname temp "%sysfunc(pathname(work))";

/* Subroutine to deal with this credential mess */
%macro creds;
	NewCred = compress(upcase(nppes_credentials), " ", "AK");
	/* Drop fake MDs */
	NewCred = tranwrd(NewCred, "DMD", "~");
	NewCred = tranwrd(NewCred, "MDT", "~");
	NewCred = tranwrd(NewCred, "NMD", "~");
	/* Keep real MDs */
	if  find(NewCred, "MD") > 0 or find(NewCred, "MEDICALDOCTOR" )>0;
%mend creds;

DATA temp.puf_2012;
	LENGTH
		npi              					$ 10
		nppes_provider_last_org_name 		$ 70
		nppes_provider_first_name 			$ 20
		nppes_provider_mi					$ 1
		nppes_credentials 					$ 20
		nppes_provider_gender				$ 1
		nppes_entity_code 					$ 1
		nppes_provider_street1 				$ 55
		nppes_provider_street2				$ 55
		nppes_provider_city 				$ 40
		nppes_provider_zip 					$ 20
		nppes_provider_state				$ 2
		nppes_provider_country				$ 2
		provider_type 						$ 43
		medicare_participation_indicator 	$ 1
		place_of_service					$ 1
		hcpcs_code       					$ 5
		hcpcs_description 					$ 256
		hcpcs_drug_indicator				$ 1
		line_srvc_cnt      					8
		bene_unique_cnt    					8
		bene_day_srvc_cnt   				8
		average_Medicare_allowed_amt   		8
		stdev_Medicare_allowed_amt  		8
		average_submitted_chrg_amt  		8
		stdev_submitted_chrg_amt   			8
		average_Medicare_payment_amt   		8
		stdev_Medicare_payment_amt   		8;

	INFILE datalines
		lrecl=32767
		dlm='09'x
		pad missover
		firstobs = 3
		dsd;

	INPUT
		npi             
		nppes_provider_last_org_name 
		nppes_provider_first_name 
		nppes_provider_mi 
		nppes_credentials 
		nppes_provider_gender 
		nppes_entity_code 
		nppes_provider_street1 
		nppes_provider_street2 
		nppes_provider_city 
		nppes_provider_zip 
		nppes_provider_state 
		nppes_provider_country 
		provider_type 
		medicare_participation_indicator 
		place_of_service 
		hcpcs_code       
		hcpcs_description 
		hcpcs_drug_indicator
		line_srvc_cnt    
		bene_unique_cnt  
		bene_day_srvc_cnt 
		average_Medicare_allowed_amt 
		stdev_Medicare_allowed_amt 
		average_submitted_chrg_amt 
		stdev_submitted_chrg_amt 
		average_Medicare_payment_amt 
		stdev_Medicare_payment_amt;

	LABEL
		npi     							= "National Provider Identifier"       
		nppes_provider_last_org_name 		= "Last Name/Organization Name of the Provider"
		nppes_provider_first_name 			= "First Name of the Provider"
		nppes_provider_mi					= "Middle Initial of the Provider"
		nppes_credentials 					= "Credentials of the Provider"
		nppes_provider_gender 				= "Gender of the Provider"
		nppes_entity_code 					= "Entity Type of the Provider"
		nppes_provider_street1 				= "Street Address 1 of the Provider"
		nppes_provider_street2 				= "Street Address 2 of the Provider"
		nppes_provider_city 				= "City of the Provider"
		nppes_provider_zip 					= "Zip Code of the Provider"
		nppes_provider_state 				= "State Code of the Provider"
		nppes_provider_country 				= "Country Code of the Provider"
		provider_type	 					= "Provider Type of the Provider"
		medicare_participation_indicator 	= "Medicare Participation Indicator"
		place_of_service 					= "Place of Service"
		hcpcs_code       					= "HCPCS Code"
		hcpcs_description 					= "HCPCS Description"
		hcpcs_drug_indicator				= "Identifies HCPCS As Drug Included in the ASP Drug List"
		line_srvc_cnt    					= "Number of Services"
		bene_unique_cnt  					= "Number of Medicare Beneficiaries"
		bene_day_srvc_cnt 					= "Number of Distinct Medicare Beneficiary/Per Day Services"
		average_Medicare_allowed_amt 		= "Average Medicare Allowed Amount"
		stdev_Medicare_allowed_amt 			= "Standard Deviation of Medicare Allowed Amount"
		average_submitted_chrg_amt 			= "Average Submitted Charge Amount"
		stdev_submitted_chrg_amt 			= "Standard Deviation of Submitted Charge Amount" 
		average_Medicare_payment_amt 		= "Average Medicare Payment Amount"
		stdev_Medicare_payment_amt 			= "Standard Deviation of Medicare Payment Amount";

		/* Only keep MDs  */
		%creds;
	datalines;
Header line 1	x
Header line 2	x
1000000001	LAST0	FIRST0	A	M.D.	F	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	Y	O	99210	Office visit	N	10	8	9	50.00	5.00	120.00	12.00	40.00	4.00
1000000002	LAST1	FIRST1	A	MD	M	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	Y	O	99211	Office visit	N	13	9	10	57.50	6.00	130.00	13.00	46.00	5.00
1000000003	LAST2	FIRST2	A	DMD	F	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	Y	O	99212	Office visit	N	16	10	11	65.00	7.00	140.00	14.00	52.00	6.00
1000000004	LAST3	FIRST3	A	NMD	M	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	Y	O	99213	Office visit	N	19	11	12	72.50	8.00	150.00	15.00	58.00	7.00
1000000005	LAST4	FIRST4	A	PA-C	F	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	Y	O	99210	Office visit	N	22	12	13	80.00	9.00	160.00	16.00	64.00	8.00
1000000001	LAST5	FIRST5	A	MD, PHD	M	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	N	O	99211	Office visit	N	25	13	14	87.50	10.00	170.00	17.00	70.00	9.00
1000000002	LAST6	FIRST6	A	MDT	F	I	1 MAIN ST		ATLANTA	30322	GA	CA	Internal Medicine	Y	O	99212	Office visit	N	28	14	15	95.00	11.00	180.00	18.00	76.00	10.00
1000000003	LAST7	FIRST7	A	M.D.	M	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	Y	O	99213	Office visit	N	31	15	16	102.50	12.00	190.00	19.00	82.00	11.00
;
RUN;




DATA temp.puf_2013;
	LENGTH
		npi              					$ 10
		nppes_provider_last_org_name 		$ 70
		nppes_provider_first_name 			$ 20
		nppes_provider_mi					$ 1
		nppes_credentials 					$ 20
		nppes_provider_gender				$ 1
		nppes_entity_code 					$ 1
		nppes_provider_street1 				$ 55
		nppes_provider_street2				$ 55
		nppes_provider_city 				$ 40
		nppes_provider_zip 					$ 20
		nppes_provider_state				$ 2
		nppes_provider_country				$ 2
		provider_type 						$ 43
		medicare_participation_indicator 	$ 1
		place_of_service					$ 1
		hcpcs_code       					$ 5
		hcpcs_description 					$ 256
		hcpcs_drug_indicator				$ 1
		line_srvc_cnt      					8
		bene_unique_cnt    					8
		bene_day_srvc_cnt   				8
		average_Medicare_allowed_amt   		8
		stdev_Medicare_allowed_amt  		8
		average_submitted_chrg_amt  		8
		stdev_submitted_chrg_amt   			8
		average_Medicare_payment_amt   		8
		stdev_Medicare_payment_amt   		8;

	INFILE datalines
		lrecl=32767
		dlm='09'x
		pad missover
		firstobs = 3
		dsd;

	INPUT
		npi             
		nppes_provider_last_org_name 
		nppes_provider_first_name 
		nppes_provider_mi 
		nppes_credentials 
		nppes_provider_gender 
		nppes_entity_code 
		nppes_provider_street1 
		nppes_provider_street2 
		nppes_provider_city 
		nppes_provider_zip 
		nppes_provider_state 
		nppes_provider_country 
		provider_type 
		medicare_participation_indicator 
		place_of_service 
		hcpcs_code       
		hcpcs_description 
		hcpcs_drug_indicator
		line_srvc_cnt    
		bene_unique_cnt  
		bene_day_srvc_cnt 
		average_Medicare_allowed_amt 
		stdev_Medicare_allowed_amt 
		average_submitted_chrg_amt 
		stdev_submitted_chrg_amt 
		average_Medicare_payment_amt 
		stdev_Medicare_payment_amt;

	LABEL
		npi     							= "National Provider Identifier"       
		nppes_provider_last_org_name 		= "Last Name/Organization Name of the Provider"
		nppes_provider_first_name 			= "First Name of the Provider"
		nppes_provider_mi					= "Middle Initial of the Provider"
		nppes_credentials 					= "Credentials of the Provider"
		nppes_provider_gender 				= "Gender of the Provider"
		nppes_entity_code 					= "Entity Type of the Provider"
		nppes_provider_street1 				= "Street Address 1 of the Provider"
		nppes_provider_street2 				= "Street Address 2 of the Provider"
		nppes_provider_city 				= "City of the Provider"
		nppes_provider_zip 					= "Zip Code of the Provider"
		nppes_provider_state 				= "State Code of the Provider"
		nppes_provider_country 				= "Country Code of the Provider"
		provider_type	 					= "Provider Type of the Provider"
		medicare_participation_indicator 	= "Medicare Participation Indicator"
		place_of_service 					= "Place of Service"
		hcpcs_code       					= "HCPCS Code"
		hcpcs_description 					= "HCPCS Description"
		hcpcs_drug_indicator				= "Identifies HCPCS As Drug Included in the ASP Drug List"
		line_srvc_cnt    					= "Number of Services"
		bene_unique_cnt  					= "Number of Medicare Beneficiaries"
		bene_day_srvc_cnt 					= "Number of Distinct Medicare Beneficiary/Per Day Services"
		average_Medicare_allowed_amt 		= "Average Medicare Allowed Amount"
		stdev_Medicare_allowed_amt 			= "Standard Deviation of Medicare Allowed Amount"
		average_submitted_chrg_amt 			= "Average Submitted Charge Amount"
		stdev_submitted_chrg_amt 			= "Standard Deviation of Submitted Charge Amount" 
		average_Medicare_payment_amt 		= "Average Medicare Payment Amount"
		stdev_Medicare_payment_amt 			= "Standard Deviation of Medicare Payment Amount";

		%creds;
	datalines;
Header line 1	x
Header line 2	x
1000000001	LAST0	FIRST0	A	M.D.	F	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	Y	O	99210	Office visit	N	10	8	9	50.00	5.00	120.00	12.00	40.00	4.00
1000000002	LAST1	FIRST1	A	MD	M	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	Y	O	99211	Office visit	N	13	9	10	57.50	6.00	130.00	13.00	46.00	5.00
1000000003	LAST2	FIRST2	A	DMD	F	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	Y	O	99212	Office visit	N	16	10	11	65.00	7.00	140.00	14.00	52.00	6.00
1000000004	LAST3	FIRST3	A	NMD	M	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	Y	O	99213	Office visit	N	19	11	12	72.50	8.00	150.00	15.00	58.00	7.00
1000000005	LAST4	FIRST4	A	PA-C	F	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	Y	O	99210	Office visit	N	22	12	13	80.00	9.00	160.00	16.00	64.00	8.00
1000000001	LAST5	FIRST5	A	MD, PHD	M	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	N	O	99211	Office visit	N	25	13	14	87.50	10.00	170.00	17.00	70.00	9.00
1000000002	LAST6	FIRST6	A	MDT	F	I	1 MAIN ST		ATLANTA	30322	GA	CA	Internal Medicine	Y	O	99212	Office visit	N	28	14	15	95.00	11.00	180.00	18.00	76.00	10.00
1000000003	LAST7	FIRST7	A	M.D.	M	I	1 MAIN ST		ATLANTA	30322	GA	US	Internal Medicine	Y	O	99213	Office visit	N	31	15	16	102.50	12.00	190.00	19.00	82.00	11.00
;
RUN;


/* Import 2014-2017 */

/*----------------------------------*/

/* Iterate at year level b/c this laptop is not built for this */
%macro collapsepuf;

	%let yr = 2012;
	%do %while (&yr. <= 2013);

	/* Calculate total spending per service at physician/year level */
	options compress=no;
	data temp.puf_psy_&yr. (drop = medicare_participation_indicator nppes_provider_country);
		set temp.puf_&yr. (keep = 
					npi             
					nppes_entity_code 			
					nppes_provider_state 
					nppes_provider_country 
					provider_type 
					medicare_participation_indicator 
					place_of_service 
					hcpcs_code       
					line_srvc_cnt    
					bene_unique_cnt  
					bene_day_srvc_cnt 
					average_Medicare_allowed_amt 
					average_Medicare_payment_amt)	;

		where medicare_participation_indicator = "Y" and nppes_provider_country = "US";

		Total_Allowed = average_Medicare_allowed_amt*line_srvc_cnt;
		Year = &yr.;

		label Total_Allowed = "Total Amt Allowed";
	run;
	options compress=binary;

	/* Roll up at physician-year level */
	proc means data = temp.puf_psy_&yr. noprint nway;
		output out = temp.puf_phyr_&yr.
		sum(line_srvc_cnt bene_unique_cnt average_Medicare_allowed_amt average_Medicare_payment_amt Total_Allowed) =;
		class npi;
		id year;
	run;

	%let yr = %eval(&yr.+1);
	%end;

%mend collapsepuf;

%collapsepuf;

data temp.puf_phyr (drop = _TYPE_ _FREQ_);
	set temp.puf_phyr_:;

	NPI_N = input(npi, best32.);
run;

proc univariate data = temp.puf_phyr outtable = summary noprint;
	var Total_Allowed line_srvc_cnt bene_unique_cnt;
run;

/* All three have same N */
proc sql noprint;
	select _NOBS_ into :N
	from summary;
quit;


/* Print the results of the steps above */
proc print data = temp.puf_phyr; run;
proc print data = summary; var _VAR_ _NOBS_ _MEAN_ _MIN_ _MAX_; run;
%put N=&N.;

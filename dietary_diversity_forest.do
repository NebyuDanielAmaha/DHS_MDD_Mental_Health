clear

* Meta-analysis  (5 Dec 2026), Stata 19.5
* Inputs are the adjusted aPRs and their model (linearized) standard errors,
* copied from Nebyu's country logs (lesotho/mozambique/nepal/zambia_check.log),
* row "nt_wm_mdd Yes" of the adjusted svy: glm models: exp(b) and Std. Err.
* The SE of log(aPR) is taken from the model rather than rebuilt from the
* t-based confidence interval 
* Lesotho has no anxiety estimate (GAD-7 not administered).
input byte outcome str22 country double apr se_expb
1 "Mozambique (2022-23)"       0.6398231 0.1011274
1 "Nepal (2022)"               0.8010248 0.1100068
1 "Zambia (2024)"              0.8419668 0.2015823
2 "Lesotho (2023-24)"          0.7911642 0.2710866
2 "Mozambique (2022-23)"       0.6249885 0.1132276
2 "Nepal (2022)"               0.9438102 0.1561643
2 "Zambia (2024)"              0.6515282 0.1573330
end

label define outcomes 1 "Anxiety" 2 "Depression"
label values outcome outcomes

* se is the model standard error of log(aPR): Stata reports SE of exp(b), so SE(log aPR) = SE(exp(b)) / exp(b)
generate double logapr = ln(apr)
generate double se = se_expb / apr

meta set logapr se, studylabel(country) random(reml) eslabel("Log prevalence ratio")

meta summarize if outcome == 1, eform
local tau_anxiety = r(tau2)

meta summarize if outcome == 2, eform
local tau_depression = r(tau2)

generate double tau2_group = `tau_anxiety' if outcome == 1
replace tau2_group = `tau_depression' if outcome == 2

generate double raw_weight = 1/(se^2 + tau2_group)
bysort outcome: egen double weight_total = total(raw_weight)
generate double weight_pct = 100*raw_weight/weight_total
label variable weight_pct "Weight (%)"

bysort outcome: egen double check_total = total(weight_pct)
list outcome country weight_pct check_total, noobs sepby(outcome)

meta forestplot _id _plot _esci weight_pct, subgroup(outcome) eform("Prevalence ratio") nooverall noohetstats noohomtest noosigtest nogsigtests nogwhomtests nogbhomtests nullrefline(lcolor(cranberry)) xlabel(0.25 0.50 1 2 4) xscale(range(0.25 4)) xtitle("Adjusted prevalence ratio") columnopts(_esci, supertitle("") title("aPR (95% CI)") format(%6.2f)) columnopts(weight_pct, title("Weight (%)") format(%6.2f)) title("Dietary diversity and symptoms of anxiety and depression") note("Random-effects REML model") name(dietary_diversity_forest, replace)

graph export "dietary_diversity_forest_V6.pdf", replace
graph export "dietary_diversity_forest_V6.png", width(3000) replace
These Octave/Matlab functions are inspired by the work of a Polish group (Skowron,Pawlak, citation coming soon) working
with discernability functions/matrices and decision rules for general information tables (of objects and attributes).
An underlying theoretical foundation is provided in the form of *rough set theory*.  
  
The primary end-use function is **decision.m**.  It takes two inputs.
- The first input is the data table, which should be a matrix with no header/labels.  It is assumed
  that each row corresponds to an object, and each column corresponds to a feature.
- The second input should be a column index for the feature you want to find decision rule for.  Note that you must select
  exactly one feature to find rules for, and all other feature columns will be used.  So, if you want to use
  a restricted set of predictor features, trim those columns out of your data matrix before feeding to decision.m.  
- The output for now is in a very crude form with each row representing a valid decision rule.
  
Aside from decision rules, the ability to find reducts with **redux.m** may be useful for other things.
The other .m files (**discernMat.m**, **manyindices.m**, **roughSets.m**) are called on by **decision.m**.    
  
The approach is based on representing a conjunction of a subset of features
(i.e. a typical entry in the discernability matrix) as a 0/1 row vector.
The process of reducing a discernability function down to its disjunctive normal form
is hacked and brute-forced using Octave/Matlab matrix algebra as best I could.  
I can't imagine it would scale to large data very well.

  

# Computational neuroscience toolbox

This contains the original codes used to analyse large population neural data with ML tools. Functions are in the utils folder, with 6 example scripts:

## 1. Multi-class SVM
   Support vector machines are designed for binary classifications, this script adapts Matlab's fitcecoc function to decode multi-class discrete variables.
## 2. PCA by bout
   PCA dimensionality reduction on population neural activity averaged over the duration of a behavioral bout. Each bout is plotted as a single dot.
## 3. PCA by trajectory
   PCA dimensionality reduction on population neural activity, each bout is plotted as a trajectory from beginning to end of the behavior.
## 4. PCA-LDA
   Sometimes, unsupervised dimensionality reduction methods like PCA are unable to capture the different neural activity during different behaviors. Linear discriminant analysis (LDA) is a supervised dimensionality reduction that maximizes difference between classes. LDA works more efficiently when the number of samples (behavioral bouts) is higher than the number of variables (neurons). So a PCA can be performed to reduce the dimensionality of large neural populations. 
## 5. Particial-least-squares regression unique variance explained
Build a particial-least-squares regression model to predict population neural activity with large-scale behavioral data. Calculate the unique variance in the neural space that is explained by selected behavioral variables. Follow unique_variance.m, briefly: calulate the total variance that can be explained by all behaviors. Then shuffle the target variable, leaving other behaviors intact, and calculate variance explained by this new matrix. The reduction of variance explained after shuffling the target behavior variable is the unique variance associated with this behavior.
## 6. Receiver Operating Characteristic (ROC) analysis
Identify neurons that are significantly tuned to behaviors/stimuli. Use neural activity to classify binary behaviors, compare classifier's performance across different thresholds by plotting the true positive rate against the false positive rate. Use area under the ROC curve as index for classification accuracy. Compare observed to 1000 shuffles to compute the p-value.

## Some of my publications that used this analysis pipline:
 (* denotes equal contribution)
• Jiang M.\*, Gu L.\*, Ma M., Li Q., Kao J., Hong W. (2025) Neural basis of cooperative behavior in biological
and artificial intelligence systems. Science. DOI: 10.1126/science.adw8151

• Raam T.\*, Li Q.\*, Gu L.\*, Elagio G., Lim K.Y., Zhang X., Correa S.M., Hong W. (2025) Neural basis of
collective social behavior during environmental challenge. Accepted Nature Neuroscience. BioRxiv Preprint:
https://doi.org/10.1101/2024.09.17.613378 

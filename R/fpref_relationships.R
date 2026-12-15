library(reshape2)
library(tidyverse)
library(visPedigree)

load("F:/rose/analysis/female preference/birds_July2026db_visPedigreeInputData.RData")

females = c("bu95bu15_2025", "gr58bk43_2025", "or25rd67_2025",
  "or87yw46_2025", "rd68rd95_2026", "wh26wh27_2025",
  "wh37gr58_2025", "wh99pu92_2026", "yw51gr72_2026",
  "rd3pu50_2026")
#  "rd76bk40_2026" "pk54bu44_2026"
femalesped <- tidyped(pedBirds, cand = females)
femalesped <- femalesped[femalesped$Ind %in% females,]

moms = femalesped$Dam
dads = femalesped$Sire

stims = c("gr65bk30_2024","pk82rd13_2024", "pu15bk16_2025",
  "rd5pu51_2025", "rd18gr48_2024", "wh35pu76_2025")

# how inbred are the male singers?
stimsped <- tidyped(pedBirds, cand = stims)
stims_f <- inbreed(stimsped)
stims_f <- stims_f[stims_f$Ind %in% stims,]
stims_f <- cbind(stims_f$Ind, stims_f$f)

# how related are females/moms/dads to singers?
females_r <- query_relationship(relateMatrix, females, stims)
females_r <- as.data.frame(as.matrix(females_r))
females_r <- rownames_to_column(females_r, var = "Subject")
DF <- data.frame(Subject = "", Stim = "", r = "")
for (i in 1:length(stims)) {
  r <- females_r[i+1]
  colnames(r) <- c("r")
  df <- data.frame(Subject = females_r$Subject,
                   Stim = rep(stims[i], length(females_r$Subject)),
                   r = r)
  DF <- rbind(DF, df)
} 

DF <- DF[-1,]

write_csv(DF, "F:/rose/analysis/female preference/female_rcoeff.csv")



moms_r <- query_relationship(relateMatrix, moms, stims)
moms_r <- as.data.frame(as.matrix(moms_r))
moms_r <- rownames_to_column(moms_r, var = "Subject")
DF <- data.frame(Subject = "", Stim = "", r = "")
for (i in 1:length(stims)) {
  r <- moms_r[i+1]
  colnames(r) <- c("r")
  df <- data.frame(Subject = moms_r$Subject,
                   Stim = rep(stims[i], length(moms_r$Subject)),
                   r = r)
  DF <- rbind(DF, df)
} 

DF <- DF[-1,]

write_csv(DF, "F:/rose/analysis/female preference/moms_rcoeff.csv")



dads_r <- query_relationship(relateMatrix, dads, stims)
dads_r <- as.data.frame(as.matrix(dads_r))
dads_r <- rownames_to_column(dads_r, var = "Subject")
DF <- data.frame(Subject = "", Stim = "", r = "")
for (i in 1:length(stims)) {
  r <- dads_r[i+1]
  colnames(r) <- c("r")
  df <- data.frame(Subject = dads_r$Subject,
                   Stim = rep(stims[i], length(dads_r$Subject)),
                   r = r)
  DF <- rbind(DF, df)
} 

DF <- DF[-1,]

write_csv(DF, "F:/rose/analysis/female preference/dads_rcoeff.csv")




# Query bird relationships
##Stumalina and Noto
query_relationship(relateMatrix, "pk49rd1_2026", "wh80pu89_2022")
##Outsider vendor breeder and his offspring
query_relationship(relateMatrix, "bk10bk41_None", "pk78br75_2022")
###Matrix of these 4
query_relationship(relateMatrix, c("pk49rd1_2026", "pk78br75_2022"), c("bk10bk41_None", "wh80pu89_2022"))

## Vizualize relationship matrix by generations
vismat(relateMatrixCompact, ped = pedBirds, by = "Gen", reorder=T,
       main = "Mean Relationship Between Generations")

## Vizualize relationship matrix by full sibling bands
vismat(relateMatrixCompact, ped = pedBirds, by = "bands_years_kids", reorder=T,
       main = "Mean Relationship Between Full-Sib Families by bands")

# Focus on all individuals in the last 7 generation that belong to a family
maxGen <- max(pedBirds$Gen)
last_7gen <- seq((maxGen-6),maxGen)
ids_last_7gen <- pedBirds[Gen %in% last_7gen & !is.na(Family), Ind]

vismat(relateMatrixCompact, ped = pedBirds, ids = ids_last_7gen, by = "bands_years_kids", labelcex = 0.5,  reorder=T, 
       main = paste("Mean Relationship Between Families in last 7 Generations by bands"))

##focus on active fams
ids_active <- pedBirds[nestActivity=="active" & !is.na(Family), Ind]
vismat(relateMatrixCompact, ped = pedBirds, ids = ids_active, by = "bands_years_kids", labelcex = 0.5,  reorder=T, 
       main = paste("Mean Relationship Between Active Breeding Families"))

###last 4 gens
last_4gen <- seq((maxGen-3),maxGen)
ids_last_4gen <- pedBirds[Gen %in% last_4gen & !is.na(Family), Ind]

vismat(relateMatrixCompact, ped = pedBirds, ids = ids_last_4gen, by = "bands_years_kids", labelcex = 0.5,  reorder=T, 
       main = paste("Mean Relationship Between Families in last 4 Generations by bands"))

#histogram of relationship coefficients
vismat(relateMatrix, type = "histogram", by = "bands_years_kids")

#Pedigree of all birds
visped(pedBirds, labelvar = "bands_years_kids", genlab = TRUE, outline = TRUE, compact = TRUE, showf = TRUE)

#pedigree of Stumpalina and Noto all the way back
visped(tidyped(pedBirds, cand = c("pk49rd1_2026", "wh80pu89_2022"), trace="all"), 
       highlight =list(ids = c("pk49rd1_2026", "wh80pu89_2022"), 
                       frame.color = "#4caf50", 
                       color = "#81c784"), compact = TRUE, genlab = TRUE, labelvar = "bands_years_kids", inbreed=T, showf = TRUE)

#pedigree of Stumpalina and Noto 3 generations the way back
tidyped(pedBirds, cand = c("pk49rd1_2026", "wh80pu89_2022"), tracegen=3)|>
  visped(compact = TRUE, genlab = TRUE, showf = TRUE)


#allBirdsWnulls <- read_delim("/Volumes/users/quinnlangdon/DBStuff/allBirds_July2026db_forPed.csv")
#allBirds <- allBirdsWnulls |> filter(!(str_starts(UUID, "Null")))
#pedBirds <- tidyped(allBirds, inbreed = TRUE)
#relateMatrix <- pedmat(pedBirds, method = "A")
#relateMatrixCompact <- pedmat(pedBirds, method = "A", compact = TRUE)

#pedBirds |> visped(genlab = TRUE, outline = TRUE, compact = TRUE, labelvar = "bands_years_kids")

#vismat(relateMatrixCompact, labelcex = 0.5)

#write.csv(as.matrix(relateMatrix), file = "/Volumes/users/quinnlangdon/DBStuff/allBirds_July2026db_relationshipMatrix_withoutNullParents.csv", row.names = TRUE)
#write_csv(pedBirds, "/Volumes/users/quinnlangdon/DBStuff/allBirds_July2026db_forVisped_wInbreeding_withoutNullParents.csv")

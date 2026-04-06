###
# BIOL498 Extra Script 3.1: Flow Chart
# Last Updated: 2/13/2026
# Author: Kelly Wu
# Purpose of script:
# Flowchart of Eligibility Critera
###

library(DiagrammeR)

grViz("
digraph blue_flowchart {
  # 1. Global Settings
  # ranksep controls the vertical gap between boxes
  graph [rankdir = TB, nodesep = 0.5, ranksep = 0.2, splines = true]

  # 2. Box Template (Blue outline, White fill, Blue Arial font)
  node [shape = box,
        style = filled,
        fillcolor = white,
        color = '#9B111E',      
        fontcolor = '#9B111E',  
        fontname = 'Arial',
        penwidth = 1.0,
        width = 3.5,
        margin = 0.2]           # Internal padding

  # 3. Arrow Template (Blue, with a gap from the boxes)
  edge [color = '#9B111E',
        fontcolor = '#9B111E',
        fontname = 'Arial',
        fontsize = 11,
        arrowhead = vee,
        arrowsize = 0.3,
        # headport/tailport create the 'air' gap effect
        headport = 'n', 
        tailport = 's']

  # 4. The Layout with Header
  subgraph cluster_0 {
    label = 'START';
    fontname = 'Arial';
    fontcolor = '#000000';
    fontsize = 14;
    color = transparent;      # Hides the cluster border

    # Define boxes inside the cluster to keep them under the header
    Step1 [label = 'Total published articles in Urban Ecosystems
    n = 2083']
    Step2 [label = 'Primary empirical articles identified 
    from search strategy 
    n = 2039']
    Step3 [label = 'The article has methods, results and 
    discussion section']
    Step4 [label = 'The article reports quantitative data']
    Step5 [label = 'The article is not a meta-analysis or review']
    Step6 [label = 'Include in analysis']
  }

  # 5. Define Connections and Arrow Text
  Step1 -> Step2 [label = '  Yes']
  Step2 -> Step3 [label = '  Yes']
  Step3 -> Step4 [label = '  Yes']
  Step4 -> Step5 [label = '  Yes']
  Step5 -> Step6 [label = '  Yes']
  
  Step6 [ color = '#008000',      # Forest Green border
         fontcolor = '#008000']  # Forest Green text
}
")

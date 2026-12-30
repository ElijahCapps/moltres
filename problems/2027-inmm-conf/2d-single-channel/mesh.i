[Mesh]
  [fuel]
    type = GeneratedMeshGenerator
    dim = 2
    xmin = 0
    xmax = 0.00625
    ymin = 0
    ymax = 1.50
    nx = 50
    ny = 150
    bias_x = 0.95
    bias_y = 1.05
  []
  [fuel_top_boundary]
    type = SideSetsAroundSubdomainGenerator
    input = fuel
    block = 0
    new_boundary = 'fuel_top'
    normal = '0 1 0'
  []
  [fuel_bottom_boundary]
    type = SideSetsAroundSubdomainGenerator
    input = fuel_top_boundary
    block = 0
    new_boundary = 'fuel_bottom'
    normal = '0 -1 0'
  []
  [delete_boundaries]
    type = BoundaryDeletionGenerator
    input = fuel_bottom_boundary
    boundary_names = 'top bottom'
  []
[]

[Mesh]
  [fuel]
    type = GeneratedMeshGenerator
    dim = 2
    xmin = 0
    xmax = 0.625
    ymin = 0
    ymax = 150
    nx = 2
    ny = 15
  []
  [moderator]
    type = GeneratedMeshGenerator
    dim = 2
    xmin = 0.625
    xmax = 4.375
    ymin = 0
    ymax = 150
    nx = 6
    ny = 15
  []
  [unit_mesh]
    type = StitchedMeshGenerator
    inputs = 'fuel moderator'
    stitch_boundaries_pairs = 'right left'
  []
  [mod_block]
    type = SubdomainBoundingBoxGenerator
    input = unit_mesh
    block_id = 1
    bottom_left = '0.625 0 0'
    top_right = '4.375 150 0'
  []
  [fuel_top_boundary]
    type = SideSetsAroundSubdomainGenerator
    input = mod_block
    block = 0
    new_boundary = 'fuel_top'
    normal = '0 1 0'
  []
  [mod_top_boundary]
    type = SideSetsAroundSubdomainGenerator
    input = fuel_top_boundary
    block = 1
    new_boundary = 'mod_top'
    normal = '0 1 0'
  []
  [fuel_bottom_boundary]
    type = SideSetsAroundSubdomainGenerator
    input = mod_top_boundary
    block = 0
    new_boundary = 'fuel_bottom'
    normal = '0 -1 0'
  []
  [mod_bottom_boundary]
    type = SideSetsAroundSubdomainGenerator
    input = fuel_bottom_boundary
    block = 1
    new_boundary = 'mod_bottom'
    normal = '0 -1 0'
  []
  [delete_boundaries]
    type = BoundaryDeletionGenerator
    input = mod_bottom_boundary
    boundary_names = 'top bottom'
  []
  [fuel_interface]
    type = SideSetsBetweenSubdomainsGenerator
    input = delete_boundaries
    primary_block = 0
    paired_block = 1
    new_boundary = 'fuel_interface'
  []
[]

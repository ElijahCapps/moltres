# Fluid transport properties
mu = 9.84e-3 # Pa s (from VTB MSRE properties at 911 K)
rho = 2041.3 # kg m^-3 (from VTB MSRE properties at 911 K)
mu_d = 4.18e-5 # Pa s (from engineering toolbox at 600 C)
rho_d = 0.05348 # kg m^-3 (from engineering toolbox at 1160 F)
U = .18085 # m s^-1 (inlet velocity from eigenvalue tutorial)
dp = 0.001825 # m (bubble diameter from Orea et al. 2025)
inlet_phase_2 = 3.4e-4 # Robinson et al. 1969

# Fluid thermal properties
k = 1.1 # W m^-1 K^-1 (from VTB MSRE properties)
Q = 1.4e7 # W m^-3 (from Robertson 1965)
cp = 2009.66 # J kg^-1 K^-1 (from VTB MSRE properties)
t_inlet = 911 # K (from Fry et al. 1968)

# Other parameters
l = 0.0125 # m (channel width from eigenvalue tutorial)

advected_interp_method = 'average'
velocity_interp_method = 'rc'
freq = 1

[GlobalParams]
  rhie_chow_user_object = 'rc'
  density_interp_method = 'average'
  mu_interp_method = 'average'
[]

[UserObjects]
  [rc]
    type = INSFVRhieChowInterpolator
    u = vel_x
    v = vel_y
    pressure = pressure
  []
[]

[Mesh]
  coord_type = RZ
  [mesh]
    type = FileMeshGenerator
    file = 'mesh.e'
  []
[]

[Variables]
  [vel_x]
    type = INSFVVelocityVariable
    initial_condition = 0
  []
  [vel_y]
    type = INSFVVelocityVariable
    initial_condition = 0
  []
  [pressure]
    type = INSFVPressureVariable
  []
  [phase_2]
    type = INSFVScalarFieldVariable
  []
  [temperature]
    type = INSFVEnergyVariable
    initial_condition = ${t_inlet}
  []
[]

[FVKernels]
  [mass_time]
    type = WCNSFVMassTimeDerivative
    drho_dt = drho_dt
    variable = pressure
  []
  [mass]
    type = INSFVMassAdvection
    variable = pressure
    advected_interp_method = ${advected_interp_method}
    velocity_interp_method = ${velocity_interp_method}
    rho = 'rho_mixture'
  []

  [u_time]
    type = WCNSFVMomentumTimeDerivative
    drho_dt = drho_dt
    rhie_chow_user_object = 'rc'
    variable = vel_x
    rho = 'rho_mixture'
    momentum_component = 'x'
  []
  [u_advection]
    type = INSFVMomentumAdvection
    variable = vel_x
    advected_interp_method = ${advected_interp_method}
    velocity_interp_method = ${velocity_interp_method}
    rho = 'rho_mixture'
    momentum_component = 'x'
  []
  [u_drift]
    type = WCNSFV2PMomentumDriftFlux
    variable = vel_x
    rho_d = ${rho_d}
    fd = 'phase_2'
    u_slip = 'vel_slip_x'
    v_slip = 'vel_slip_y'
    momentum_component = 'x'
  []
  [u_viscosity]
    type = INSFVMomentumDiffusion
    variable = vel_x
    mu = 'mu_mixture'
    limit_interpolation = true
    momentum_component = 'x'
  []
  [u_pressure]
    type = INSFVMomentumPressure
    variable = vel_x
    momentum_component = 'x'
    pressure = pressure
  []
  [u_gravity]
    type = INSFVMomentumGravity
    gravity = '0 -9.81 0'
    momentum_component = 'x'
    rhie_chow_user_object = 'rc'
    variable = vel_x
    rho = rho_mixture
  []
  [u_friction]
    type = PINSFVMomentumFriction
    Darcy_name = Darcy_coefficient_vec
    is_porous_medium = false
    momentum_component = x
    mu = mu_mixture
    rho = rho_mixture
    variable = vel_x
  []
  [u_radial]
    type = INSFVMomentumViscousSourceRZ
    momentum_component = 'x'
    mu = mu_mixture
    rhie_chow_user_object = 'rc'
    variable = vel_x
  []

  [v_time]
    type = WCNSFVMomentumTimeDerivative
    drho_dt = drho_dt
    rhie_chow_user_object = 'rc'
    variable = vel_y
    rho = 'rho_mixture'
    momentum_component = 'y'
  []
  [v_advection]
    type = INSFVMomentumAdvection
    variable = vel_y
    advected_interp_method = ${advected_interp_method}
    velocity_interp_method = ${velocity_interp_method}
    rho = 'rho_mixture'
    momentum_component = 'y'
  []
  [v_drift]
    type = WCNSFV2PMomentumDriftFlux
    variable = vel_y
    rho_d = ${rho_d}
    fd = 'phase_2'
    u_slip = 'vel_slip_x'
    v_slip = 'vel_slip_y'
    momentum_component = 'y'
  []
  [v_viscosity]
    type = INSFVMomentumDiffusion
    variable = vel_y
    mu = 'mu_mixture'
    limit_interpolation = true
    momentum_component = 'y'
  []
  [v_pressure]
    type = INSFVMomentumPressure
    variable = vel_y
    momentum_component = 'y'
    pressure = pressure
  []
  [v_gravity]
    type = INSFVMomentumGravity
    gravity = '0 -9.81 0'
    momentum_component = 'y'
    rhie_chow_user_object = 'rc'
    variable = vel_y
    rho = rho_mixture
  []
  [v_friction]
    type = PINSFVMomentumFriction
    Darcy_name = Darcy_coefficient_vec
    is_porous_medium = false
    momentum_component = y
    mu = mu_mixture
    rho = rho_mixture
    variable = vel_y
  []

  [phase_2_time]
    type = FVFunctorTimeKernel
    variable = phase_2
    functor = phase_2
  []
  [phase_2_advection]
    type = INSFVScalarFieldAdvection
    variable = phase_2
    u_slip = 'vel_slip_x'
    v_slip = 'vel_slip_y'
    velocity_interp_method = ${velocity_interp_method}
    advected_interp_method = 'upwind'
  []

  [t_time]
    type = WCNSFVEnergyTimeDerivative
    drho_dt = 'drho_dt'
    dh_dt = dh_dt
    rho = rho_mixture
    variable = temperature
  []
  [t_advection]
    type = INSFVEnergyAdvection
    rhie_chow_user_object = 'rc'
    variable = temperature
  []
  [t_diffusion]
    type = FVDiffusion
    coeff = ${k}
    variable = temperature
  []
  [t_source]
    type = FVCoupledForce
    v = ${Q}
    variable = temperature
  []
[]

[FVBCs]
  [inlet-u]
    type = INSFVInletVelocityBC
    boundary = 'fuel_bottom'
    variable = vel_x
    functor = '0'
  []
  [inlet-v]
    type = INSFVInletVelocityBC
    boundary = 'fuel_bottom'
    variable = vel_y
    functor = '${U}'
  []
  [center-u]
    type = INSFVSymmetryVelocityBC
    boundary = 'left'
    momentum_component = 'x'
    mu = 'mu_mixture'
    rhie_chow_user_object = ${velocity_interp_method}
    u = vel_x
    v = vel_y
    variable = vel_x
  []
  [center-v]
    type = INSFVSymmetryVelocityBC
    boundary = 'left'
    momentum_component = 'y'
    mu = 'mu_mixture'
    rhie_chow_user_object = ${velocity_interp_method}
    u = vel_x
    v = vel_y
    variable = vel_y
  []
  [center-p]
    type = INSFVSymmetryPressureBC
    boundary = 'left'
    variable = pressure
  []
  [walls-u]
    type = INSFVNoSlipWallBC
    boundary = 'right'
    variable = vel_x
    function = 0
  []
  [walls-v]
    type = INSFVNoSlipWallBC
    boundary = 'right'
    variable = vel_y
    function = 0
  []
  [outlet_p]
    type = INSFVOutletPressureBC
    boundary = 'fuel_top'
    variable = pressure
    function = '0'
  []
  [inlet_phase_2]
    type = FVFunctionDirichletBC
    boundary = 'fuel_bottom'
    function = '0.5*${inlet_phase_2}*(1+sin(2*pi*t*${freq}))'
    variable = phase_2
  []
  [inlet-t]
    type = FVFunctionDirichletBC
    boundary = 'fuel_bottom'
    function = '${t_inlet}'
    variable = temperature
  []
[]

[AuxVariables]
  [drag_coefficient]
    type = MooseVariableFVReal
  []
  [rho_mixture_var]
    type = MooseVariableFVReal
  []
  [mu_mixture_var]
    type = MooseVariableFVReal
  []
  [vel_slip_x_var]
    type = MooseVariableFVReal
  []
  [vel_slip_y_var]
    type = MooseVariableFVReal
  []
[]

[AuxKernels]
  [populate_cd]
    type = FunctorAux
    variable = drag_coefficient
    functor = 'Darcy_coefficient'
  []
  [populate_rho_mixture_var]
    type = FunctorAux
    variable = rho_mixture_var
    functor = 'rho_mixture'
  []
  [populate_mu_mixture_var]
    type = FunctorAux
    variable = mu_mixture_var
    functor = 'mu_mixture'
  []
  [populate_vx_slip_var]
    type = FunctorAux
    variable = vel_slip_x_var
    functor = 'vel_slip_x'
  []
  [populate_vy_slip_var]
    type = FunctorAux
    variable = vel_slip_y_var
    functor = 'vel_slip_y'
  []
[]

[FunctorMaterials]
  [dphase_2_dt]
    type = ADGenericFunctorTimeDerivativeMaterial
    prop_names = 'dphase_2_dt'
    prop_values = 'phase_2'
  []
  [drho_dt]
    type = ADParsedFunctorMaterial
    property_name = drho_dt
    functor_names = 'dphase_2_dt'
    expression = '(${rho_d} - ${rho}) * dphase_2_dt'
  []
  [populate_u_slip]
    type = WCNSFV2PSlipVelocityFunctorMaterial
    slip_velocity_name = 'vel_slip_x'
    momentum_component = 'x'
    u = 'vel_x'
    v = 'vel_y'
    rho = ${rho}
    mu = 'mu_mixture'
    rho_d = ${rho_d}
    particle_diameter = ${dp}
    linear_coef_name = 'Darcy_coefficient'
    gravity = '0 -9.81 0'
  []
  [populate_v_slip]
    type = WCNSFV2PSlipVelocityFunctorMaterial
    slip_velocity_name = 'vel_slip_y'
    momentum_component = 'y'
    u = 'vel_x'
    v = 'vel_y'
    rho = ${rho}
    mu = 'mu_mixture'
    rho_d = ${rho_d}
    particle_diameter = ${dp}
    linear_coef_name = 'Darcy_coefficient'
    gravity = '0 -9.81 0'
  []
  [compute_phase_1]
    type = ADParsedFunctorMaterial
    property_name = phase_1
    functor_names = 'phase_2'
    expression = '1 - phase_2'
  []
  [CD]
    type = NSFVDispersePhaseDragFunctorMaterial
    rho = 'rho_mixture'
    mu = mu_mixture
    u = 'vel_x'
    v = 'vel_y'
    particle_diameter = ${dp}
  []
  [mixing_material]
    type = NSFVMixtureFunctorMaterial
    phase_2_names = '${rho} ${mu}'
    phase_1_names = '${rho_d} ${mu_d}'
    prop_names = 'rho_mixture mu_mixture'
    phase_1_fraction = 'phase_2'
  []
  [cp]
    type = ADGenericFunctorMaterial
    prop_names = 'cp'
    prop_values = ${cp}
  []
  [h]
    type = INSFVEnthalpyFunctorMaterial
    rho = 'rho_mixture'
    temperature = temperature
  []
[]

[Executioner]
  type = Transient
  scheme = bdf2

  solve_type = 'NEWTON'
  petsc_options = '-snes_converged_reason -ksp_converged_reason -snes_linsearch_monitor'
  petsc_options_iname = '-pc_type -sub_pc_type -ksp_gmres_restart -pc_asm_overlap -sub_pc_factor_shift_type'
  petsc_options_value = 'asm      lu           200                1               NONZERO'
  line_search = 'none'

  nl_rel_tol = 1e-6
  dt = 0.01
  end_time = 5.0
[]

[Preconditioning]
  [SMP]
    type = SMP
    full = true
    petsc_options_iname = '-pc_type -pc_factor_shift_type'
    petsc_options_value = 'lu       NONZERO'
  []
[]

[Outputs]
  [out]
    type = Exodus
    execute_on = 'TIMESTEP_END'
  []
[]

[Postprocessors]
  [Re]
    type = ParsedPostprocessor
    expression = '${rho} * ${l} * ${U}'
  []
  [rho_outlet]
    type = SideAverageValue
    boundary = 'fuel_top'
    variable = 'rho_mixture_var'
  []
  [vslip_x]
    type = SideExtremeValue
    boundary = 'left'
    variable = 'vel_slip_x_var'
  []
  [vslip_y]
    type = SideExtremeValue
    boundary = 'left'
    variable = 'vel_slip_y_var'
  []
  [vslip_value]
    type = ParsedPostprocessor
    expression = 'sqrt(vslip_x*vslip_x + vslip_y*vslip_y)*vslip_x/abs(vslip_x)'
    pp_names = 'vslip_x vslip_y'
  []
[]

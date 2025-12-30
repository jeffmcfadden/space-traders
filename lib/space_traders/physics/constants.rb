module SpaceTraders
  module Physics
    module Constants
      # Speed of light (m/s)
      SPEED_OF_LIGHT = 299_792_458.0

      # Gravitational constant (m³/kg/s²)
      GRAVITATIONAL_CONSTANT = 6.67430e-11

      # Base damage rate per million km traveled
      # (used as a baseline before armor reductions)
      BASE_DAMAGE_RATE_PER_MILLION_KM = 0.1

      # Energy conversion factor for fuel calculations
      # 1 kg of fuel = E = mc²
      # Result in Joules per kg
      FUEL_ENERGY_PER_KG = SPEED_OF_LIGHT ** 2

      # Default tick duration in seconds
      DEFAULT_TICK_DURATION = 1.0

      # Mathematical constants
      TWO_PI = 2.0 * Math::PI

      # Unit conversions
      KM_TO_M = 1000.0
      M_TO_KM = 1.0 / 1000.0
      MILLION_KM = 1_000_000.0
    end
  end
end

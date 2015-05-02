CONSTANTS = YAML.load_file("#{Rails.root}/config/constants.yml")
Constants = ConstantLoader.load("#{Rails.root}/config/constants.yml")
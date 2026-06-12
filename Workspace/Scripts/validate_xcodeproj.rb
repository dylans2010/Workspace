require 'xcodeproj'

project_path = 'Workspace.xcodeproj'

unless Dir.exist?(project_path)
  puts "Error: #{project_path} does not exist."
  exit 1
end

project = Xcodeproj::Project.open(project_path)

# 1. Check Targets
targets = project.targets.map(&:name)
expected_targets = ['Workspace', 'WorkspaceTests']
expected_targets.each do |target_name|
  unless targets.include?(target_name)
    puts "Error: Target '#{target_name}' not found."
    exit 1
  end
end
puts "✓ Targets found: #{targets.join(', ')}"

# 2. Check Build Settings for Workspace Target
app_target = project.targets.find { |t| t.name == 'Workspace' }
app_target.build_configurations.each do |config|
  settings = config.build_settings
  {
    'SWIFT_VERSION' => '6.0',
    'MACOSX_DEPLOYMENT_TARGET' => '15.0',
    'SDKROOT' => 'macosx',
    'GENERATE_INFOPLIST_FILE' => 'YES'
  }.each do |key, expected_value|
    actual_value = settings[key]
    unless actual_value == expected_value
      puts "Error: Build setting '#{key}' for target 'Workspace' in configuration '#{config.name}' is '#{actual_value}', expected '#{expected_value}'."
      exit 1
    end
  end
end
puts "✓ Build settings for 'Workspace' verified."

# 3. Check Source Files
app_source_files = app_target.source_build_phase.files.map { |f| f.file_ref.path }
expected_files = [
  'Workspace/Sources/App/WorkspaceApp.swift',
  'Workspace/Sources/App/MainContentView.swift'
]
expected_files.each do |file_path|
  unless app_source_files.include?(file_path)
    puts "Error: File '#{file_path}' not found in 'Workspace' target source files."
    exit 1
  end
end
puts "✓ Essential source files found in 'Workspace' target."

# 4. Check Resources
app_resource_files = app_target.resources_build_phase.files.map { |f| f.file_ref.path }
unless app_resource_files.include?('Workspace/Resources/Assets.xcassets')
  puts "Error: Assets.xcassets not found in 'Workspace' target resource files."
  exit 1
end
puts "✓ Resources verified."

puts "Validation Successful! Project is well-formed."

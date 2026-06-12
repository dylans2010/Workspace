require 'xcodeproj'
require 'fileutils'

project_path = 'Workspace.xcodeproj'
project = Xcodeproj::Project.new(project_path)

# Create App Target
app_target = project.new_target(:application, 'Workspace', :osx, '15.0')
app_target.build_configurations.each do |config|
  config.build_settings.merge!({
    'PRODUCT_BUNDLE_IDENTIFIER' => 'com.workspace.app',
    'ASSETCATALOG_COMPILER_APPICON_NAME' => 'AppIcon',
    'ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME' => 'AccentColor',
    'SWIFT_VERSION' => '6.0',
    'MACOSX_DEPLOYMENT_TARGET' => '15.0',
    'SDKROOT' => 'macosx',
    'GENERATE_INFOPLIST_FILE' => 'YES',
    'INFOPLIST_KEY_NSPrincipalClass' => 'NSApplication',
    'CODE_SIGN_ENTITLEMENTS' => 'Workspace/Resources/Workspace.entitlements',
    'ENABLE_HARDENED_RUNTIME' => 'YES'
  })
end

# Create Test Target
test_target = project.new_target(:unit_test_bundle, 'WorkspaceTests', :osx, '15.0')
test_target.add_dependency(app_target)
test_target.build_configurations.each do |config|
  config.build_settings.merge!({
    'PRODUCT_BUNDLE_IDENTIFIER' => 'com.workspace.appTests',
    'SWIFT_VERSION' => '6.0',
    'MACOSX_DEPLOYMENT_TARGET' => '15.0',
    'SDKROOT' => 'macosx',
    'BUNDLE_LOADER' => '$(TEST_HOST)',
    'TEST_HOST' => "$(BUILT_PRODUCTS_DIR)/Workspace.app/Contents/MacOS/Workspace"
  })
end

# Add Security framework
app_target.add_system_frameworks(['Security'])

# Helper to add files recursively
def add_files_recursively(group, path, target)
  Dir.foreach(path) do |entry|
    next if entry == '.' || entry == '..' || entry == '.DS_Store'
    full_path = File.join(path, entry)
    if File.directory?(full_path)
      sub_group = group.find_subpath(entry, true)
      add_files_recursively(sub_group, full_path, target)
    else
      file_ref = group.new_reference(full_path)
      target.add_file_references([file_ref])
    end
  end
end

# Add Sources
sources_group = project.main_group.find_subpath('Workspace/Sources', true)
add_files_recursively(sources_group, 'Workspace/Sources', app_target)

# Add Resources
resources_group = project.main_group.find_subpath('Workspace/Resources', true)
assets_ref = resources_group.new_reference('Workspace/Resources/Assets.xcassets')
app_target.add_resources([assets_ref])
entitlements_ref = resources_group.new_reference('Workspace/Resources/Workspace.entitlements')

# Add Tests
tests_group = project.main_group.find_subpath('Workspace/Tests', true)
add_files_recursively(tests_group, 'Workspace/Tests', test_target)

project.save
puts "Successfully generated Workspace.xcodeproj"

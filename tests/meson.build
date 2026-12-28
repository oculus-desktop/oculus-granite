style_manager_test = executable(
    'style-manager-test',
    'StyleManagerTest.vala',
    dependencies: libgranite_dep,
    build_by_default: false
)

# Needs a display
test('style-manager', style_manager_test, protocol: 'tap')

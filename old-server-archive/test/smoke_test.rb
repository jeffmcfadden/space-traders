class SmokeTest < TLDR
  def test_truth
    assert true
  end

  def test_database_connection
    assert db, "Database connection should exist"
    assert db.test_connection, "Database connection should work"
  end

  def test_space_traders_module_exists
    assert defined?(SpaceTraders), "SpaceTraders module should be defined"
  end

  def test_environment_is_test
    assert_equal "test", SpaceTraders.env
  end
end

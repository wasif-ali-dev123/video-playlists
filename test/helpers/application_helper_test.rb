# frozen_string_literal: true

require 'test_helper'

class ApplicationHelperTest < ActionView::TestCase
  test 'bootstrap_class_for returns alert-danger for alert flash type' do
    assert_equal 'alert-danger', bootstrap_class_for('alert')
  end

  test 'bootstrap_class_for returns alert-success for notice flash type' do
    assert_equal 'alert-success', bootstrap_class_for('notice')
  end

  test 'bootstrap_class_for returns alert-info for unknown flash types' do
    assert_equal 'alert-info', bootstrap_class_for('info')
    assert_equal 'alert-info', bootstrap_class_for('warning')
  end
end

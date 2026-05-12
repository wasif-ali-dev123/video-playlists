# frozen_string_literal: true

module ApplicationHelper
  def bootstrap_class_for(flash_type)
    case flash_type
    when 'alert'  then 'alert-danger'
    when 'notice' then 'alert-success'
    else               'alert-info'
    end
  end
end

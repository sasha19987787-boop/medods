module RecurrenceMatchers
  module_function

  def matches_rule?(template, date)
    # Явный вызов методов по типу периодичности исключает скрытые NameError
    case template.recurrence_type.to_s
    when "single"         then match_single?(template, date)
    when "daily"          then match_daily?(template, date)
    when "monthly"        then match_monthly?(template, date)
    when "specific_dates" then match_specific_dates?(template, date)
    when "parity"         then match_parity?(template, date)
    else false
    end
  end

  def match_single?(template, date)
    date == template.start_date
  end

  def match_daily?(template, date)
    params = template.recurrence_params.with_indifferent_access
    interval = [ params["every_n_days"].to_i, 1 ].max
    days_passed = (date - template.start_date).to_i

    days_passed >= 0 && (days_passed % interval).zero?
  end

  def match_specific_dates?(template, date)
    params = template.recurrence_params.with_indifferent_access
    allowed_dates = Array(params["dates"])
    allowed_dates.include?(date.to_s)
  end

  def match_parity?(template, date)
    params = template.recurrence_params.with_indifferent_access
    case params["kind"]
    when "even" then date.day.even?
    when "odd"  then date.day.odd?
    else false
    end
  end

  def match_monthly?(template, date)
    params = template.recurrence_params.with_indifferent_access
    target_day = params["day_of_month"].to_i
    last_day_of_month = date.end_of_month.day

    if target_day > last_day_of_month
      date == date.end_of_month
    else
      date.day == target_day
    end
  end
end

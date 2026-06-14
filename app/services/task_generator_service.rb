class TaskGeneratorService
  include RecurrenceMatchers

  def initialize(start_date:, end_date:)
    @start_date = start_date.is_a?(String) ? Date.parse(start_date) : start_date
    @end_date = end_date.is_a?(String) ? Date.parse(end_date) : end_date
  end

  def call
    # Нативный синтаксис ActiveRecord автоматически решает проблемы часовых поясов СУБД
    templates = TaskTemplate.includes(:tags)
                            .where(start_date: ..@end_date)
                            .where("end_date IS NULL OR end_date >= ?", @start_date)

    templates.flat_map do |template|
      gen_start = [ @start_date, template.start_date ].max
      gen_end = template.end_date ? [ @end_date, template.end_date ].min : @end_date
      next [] if gen_start > gen_end

      instances = template.task_instances.where(date: gen_start..gen_end).index_by(&:date)

      (gen_start..gen_end).select { |date| matches_rule?(template, date) }.map do |date|
        inst = instances[date]
        {
          id: inst&.id,
          task_template_id: template.id,
          title: template.title,
          description: template.description,
          date: date.to_s,
          status: inst ? inst.status.to_s : "pending",
          custom_time: inst&.custom_time&.strftime("%H:%M"),
          tags: template.tags.map(&:name)
        }
      end
    end.sort_by { |task| task[:date] }
  end
end

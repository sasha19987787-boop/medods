SYSTEM_TAGS = %w[Отчетность операции звонок].freeze
SYSTEM_TAGS.each { Tag.find_or_create_by!(name: _1) }

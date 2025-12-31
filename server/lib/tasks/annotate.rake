namespace :db do
  desc "Annotate models with schema information"
  task :annotate do
    require_relative "../../lib/space_traders"

    db = SpaceTraders::Database.connection

    # Get all model files
    model_files = Dir["lib/space_traders/models/*.rb"].reject { |f| f.end_with?("base.rb") }

    model_files.each do |file|
      # Extract class name from file
      class_name = File.basename(file, ".rb").split("_").map(&:capitalize).join

      begin
        # Get the model class
        model_class = SpaceTraders::Models.const_get(class_name)
        next unless model_class.respond_to?(:table_name)

        table_name = model_class.table_name
        next unless db.table_exists?(table_name)

        # Get schema information
        schema = db.schema(table_name)

        # Build annotation
        annotation = []
        annotation << "# == Schema Information"
        annotation << "#"
        annotation << "# Table name: #{table_name}"
        annotation << "#"

        # Find the longest column name for alignment
        max_length = schema.map { |col| col[0].to_s.length }.max

        schema.each do |col_name, col_info|
          type = col_info[:type]
          null = col_info[:allow_null] ? "" : ", not null"
          default = col_info[:default] ? ", default: #{col_info[:default]}" : ""
          primary = col_info[:primary_key] ? ", primary key" : ""

          line = "#  #{col_name.to_s.ljust(max_length)} :#{type}#{primary}#{null}#{default}"
          annotation << line
        end

        # Add indexes
        indexes = db.indexes(table_name)
        if indexes.any?
          annotation << "#"
          annotation << "# Indexes:"
          indexes.each do |name, info|
            cols = info[:columns].join(", ")
            unique = info[:unique] ? " UNIQUE" : ""
            annotation << "#  #{name}#{unique} (#{cols})"
          end
        end

        annotation << "#"

        # Read the file
        content = File.read(file)

        # Remove all old annotations - match comment blocks containing schema info
        # Match blocks that contain "primary key" or "Indexes:"
        loop do
          before = content
          # Match any multi-line comment block ending with standalone "#\n" that contains "primary key" or "Indexes:"
          if content =~ /(^#.*\n)+/m
            content = content.gsub(/(^#[^\n]*\n)+/) do |match|
              if match.include?("primary key") || match.include?("Indexes:") || match.include?("Table name:")
                ""
              else
                match
              end
            end
          end
          break if before == content
        end

        # Remove trailing whitespace/newlines
        content = content.rstrip

        # Add new annotation at the bottom
        content += "\n\n" + annotation.join("\n") + "\n"

        # Write back to file
        File.write(file, content)

        puts "✓ Annotated #{file}"
      rescue => e
        puts "✗ Failed to annotate #{file}: #{e.message}"
      end
    end

    puts "\nDone! Run 'rake db:annotate' to update annotations after schema changes."
  end
end

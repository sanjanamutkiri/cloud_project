# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

puts "Seeding database..."

# Create thresholds
puts "Creating/Updating thresholds..."
Threshold.find_or_create_by!(metric_type: 'cpu') do |t|
  t.warning_level = 75.0
  t.critical_level = 90.0
end

Threshold.find_or_create_by!(metric_type: 'memory') do |t|
  t.warning_level = 80.0
  t.critical_level = 95.0
end

Threshold.find_or_create_by!(metric_type: 'network') do |t|
  t.warning_level = 1_000_000.0
  t.critical_level = 5_000_000.0
end

puts "Thresholds seeded: #{Threshold.count}"



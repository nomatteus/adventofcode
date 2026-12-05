require 'pry'

input = IO.read('./input').strip.split('')
# input = IO.read('./input_small').strip.split('')

waypoints = "roygbv".split('')
@waypoints_to_index = waypoints.map.with_index { |w, i| [w, i] }.to_h
# obbvb

def distance(curpos, nextpos)
  dist = @waypoints_to_index[nextpos] - @waypoints_to_index[curpos]
  # Must always move forward
  dist = dist + 6 if dist <= 0
  dist
end


# binding.pry

current_waypoint = 'r'
total_distance = 0
input.each do |next_waypoint|
  puts "from #{current_waypoint} to #{next_waypoint} is distance #{distance(current_waypoint, next_waypoint)}"
  total_distance += distance(current_waypoint, next_waypoint)
  puts "distance is now #{total_distance}"
  current_waypoint = next_waypoint
end


part1 = total_distance
part2 = 

puts "Part 1: #{part1}"
puts "Part 2: #{part2}"

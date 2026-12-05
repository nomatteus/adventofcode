require 'pry'
require 'matrix'

input_file = './input'
# input_file = './input_small'
tree_grid = IO.read(input_file).strip.split.map { |row| row.split('') }

TREE = '#'
GROUND = '.'

class TreeGrid
  def initialize(tree_grid)
    @tree_grid = tree_grid
    @size = @tree_grid.size

    # Check assumptions
    raise "Grid is not square" unless @tree_grid.size == @tree_grid.first.size
    raise "Invalid size, grid must be at least 2x2" unless @size > 1
  end

  # Assuming (i, j) is top left, is there a square at the given position in any size or rotation?
  def squares_at(i, j, allow_rotation: true)
    # First (top left) square must be a tree
    return [] unless @tree_grid[i][j] == TREE

    # Check all potential square sizes and rotations
    squares_found = []
    potential_square_sizes.each do |potential_size|
      # 0th rotation is standard square (no rotation)
      potential_rotations = allow_rotation ? 0..(potential_size-2) : [0]

      # puts "------ size: #{potential_size}"
      potential_rotations.each do |potential_rotation|
        # puts "--------- rotation: #{potential_rotation}"
        if square_at_size_and_rotation?(i, j, size: potential_size, rotation: potential_rotation)
          # puts "Square found at (#{i}, #{j}) with size #{potential_size} and rotation #{potential_rotation}"
          squares_found << { top_left: [i, j], size: potential_size, rotation: potential_rotation }
        end
      end
    end

    squares_found
  end

  private

  def tree_at?(i, j)
    return false unless i >= 0 && j >=0 && i < @size && j < @size

    @tree_grid[i][j] == TREE
  end

  def potential_square_sizes
    2..@size
  end

  def square_at_size_and_rotation?(i, j, size:, rotation:)
    top_left = Vector[i, j]

    corners = [      
      Vector[0, 0], # Always in reference to topmost point (top left or top if rotated)
      Vector[0 + rotation, (size - 1) - rotation],
      Vector[(size - 1), size - 1 - rotation * 2],
      Vector[(size - 1) - rotation, 0 - rotation],
    ]

    corners.all? do |corner_vector|
      position = top_left + corner_vector
      tree_at?(*position)
    end
  end
end

tg = TreeGrid.new(tree_grid)

# Part 1
num_squares = 0
tree_grid.each.with_index do |row, i|
  row.each.with_index do |char, j|
    squares_found = tg.squares_at(i, j, allow_rotation: false)
    # puts "squares found: #{squares_found}" unless squares_found.empty?
    num_squares += squares_found.size
  end
end
part1 = num_squares
puts "Part 1: #{part1}" # 408

# Part 2
num_squares2 = 0
tree_grid.each.with_index do |row, i|
  row.each.with_index do |char, j|
    squares_found = tg.squares_at(i, j, allow_rotation: true)
    # puts "squares found: #{squares_found}" unless squares_found.empty?
    num_squares2 += squares_found.size
  end
end

part2 = num_squares2
puts "Part 2: #{part2}" # 2529

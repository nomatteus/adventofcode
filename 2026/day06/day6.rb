require 'pry'
require 'matrix'
require 'set'

input_file = './input'
# input_file = './input_small'
input = IO.read(input_file).strip.split

LightNodeInput = Struct.new(:id, :neighbour_ids)

# Direction vectors
UP = Vector[0, 1]
DOWN = Vector[0, -1]
LEFT = Vector[-1, 0]
RIGHT = Vector[1, 0]

# Parse Nodes
nodes = []
input.each do |line|
  light_id_text, neighbour_ids_text = line.split('-')
  light_id = light_id_text.to_i
  neighbour_ids = neighbour_ids_text.split(',').map(&:to_i)

  nodes << LightNodeInput.new(light_id, neighbour_ids)
end

class LightNode
  attr_accessor :id, 
    :neighbours,
    :coords,
    :neighbour_top,     # ??
    :neighbour_bottom,
    :neighbour_left,
    :neighbour_right

  def initialize(id)
    @id = id
    @neighbours = []
  end

  def is_corner?
    neighbours.size == 2
  end

  def is_edge?
    neighbours.size == 3
  end

  # Do we know the coords of this node yet?
  def has_coords?
    !coords.nil?
  end

  def eql?(other)
    other.is_a?(LightNode) && id == other.id
  end
end

class Grid
  attr_reader :nodes, 
    :nodes_by_id, 
    :grid_size,
    :min_x,
    :max_x,
    :min_y,
    :max_y

  def initialize(node_inputs)
    @nodes = []
    @nodes_by_id = {}

    # Create Nodes
    unique_node_ids = node_inputs.map { |n| [n.id] + n.neighbour_ids}.flatten.uniq
    unique_node_ids.each do |node_id|
      node = LightNode.new(node_id)
      @nodes << node
      @nodes_by_id[node_id] = node
    end

    # Assign Neighbours
    node_inputs.each do |node_input|
      node = @nodes_by_id[node_input.id]
      node_input.neighbour_ids.each do |neighbour_id|
        node.neighbours << @nodes_by_id[neighbour_id]
        # Assign the reverse as well
        @nodes_by_id[neighbour_id].neighbours << node
      end
    end

    # Puzzle guarantees a square, so we can calculate the grid size
    @grid_size = Math.sqrt(nodes.size).to_i
    puts "Grid size is #{grid_size}"

    # Our grid will start at 0,0 and be positive
    @min_x = @min_y = 0
    @max_x = @max_y = @grid_size - 1
  end

  # May need these
  def corner_nodes
    @nodes.select { |n| n.neighbours.size == 2 }
  end

  # Does not include corners
  def edge_nodes
    @nodes.select { |n| n.neighbours.size == 3 }
  end

  def empty?
    @nodes.empty?
  end

  def is_corner_coord?(coord)
    return true if coord[0] == min_x && coord[1] == min_y
    return true if coord[0] == min_x && coord[1] == max_y
    return true if coord[0] == max_x && coord[1] == min_y
    return true if coord[0] == max_x && coord[1] == max_y
    false
  end

  def is_edge_coord?(coord)
    coord[0] == min_x || coord[0] == max_x || coord[1] == min_y || coord[1] == max_y
  end

  # Nodes by their coords (1:1 mapping)
  def nodes_by_coords
    nodes_with_coords = nodes.select(&:has_coords?)
    nodes_with_coords.group_by(&:coords).transform_values(&:first)
  end

  # Display grid, i.e. only nodes with known coords
  def display_grid
    # Figure out the dimensions of the grid

    # Width of IDs based on max size
    num_display_width = nodes.map(&:id).max.to_s.length

    # Build grid starting from top left, so y values in reverse but x values in order
    max_y.downto(min_y).each do |y|
      min_x.upto(max_x).each do |x|
        # Lookup node at coord
        node = nodes_by_coords[Vector[x, y]]
        # binding.pry
        print node.nil? ? ''.ljust(num_display_width) : node.id.to_s.ljust(num_display_width)
        print '- ' if x != max_x
      end
      
      if y != min_y
        print "\n"
        min_x.upto(max_x).each do |x|
          print '|'.ljust(num_display_width)
          print '  '
        end
      end
      print "\n"
    end
  end
end

grid = Grid.new(nodes)

# Pick a corner node as the starting point and assign it 0,0 and assume bottom left
bottom_left_node = grid.corner_nodes.first
bottom_left_node.coords = Vector[0, 0]
# Then arbitrarily assign right and top node.
right_node = bottom_left_node.neighbours[0]
right_node.coords = bottom_left_node.coords + RIGHT

top_node = bottom_left_node.neighbours[1]
top_node.coords = bottom_left_node.coords + UP

# Processed nodes means they have their position set already
processed_nodes = Set.new([bottom_left_node, right_node, top_node])

# Iterate by column left to right to fill in all other nodes based on their neighbours
grid.min_x.upto(grid.max_x) do |x|
  grid.min_y.upto(grid.max_y) do |y|
    # all y's, so 1 column
    coords = Vector[x, y]
    # puts "Looking at coord #{coords}"
    node = grid.nodes_by_coords[coords]
    
    # Skip if coord already set
    next unless node.nil?

    # Coord not set, so need to check neighbours to figure it out. 
    # We're moving from bottom to top, and then left to right, so should be able to always infer from left and bottom
    left = grid.nodes_by_coords[coords + LEFT]
    bottom = grid.nodes_by_coords[coords + DOWN]

    # Check neighbouring coords to see if we can figure out what should go here
    if grid.is_corner_coord?(coords)
      # Can check left or bottom neighbour to find the corner node
      node = (Array(left&.neighbours).concat(Array(bottom&.neighbours)).select(&:is_corner?).uniq - processed_nodes.to_a).first
    elsif grid.is_edge_coord?(coords)
      node = (Array(left&.neighbours).concat(Array(bottom&.neighbours)).select(&:is_edge?).uniq - processed_nodes.to_a).first
    else
      # Internal node, check neighbours to find the intersection (ie common neighbour that hasn't yet been selected),
      intersection = Array(left.neighbours) & Array(bottom.neighbours)
      nodes = intersection - processed_nodes.to_a
      raise "Error: Zero or more than one node found" if nodes.size != 1
      node = nodes.first
    end
    node.coords = coords
    processed_nodes << node
  end
end

grid.display_grid

center_coord = Vector[grid.grid_size / 2, grid.grid_size / 2]
center_node = grid.nodes_by_coords[center_coord]

part1 = center_node.id
part2 = 

puts "Part 1: #{part1}" # 1249
puts "Part 2: #{part2}"

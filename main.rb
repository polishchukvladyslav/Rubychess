require_relative '.bundle/ruby/2.5.0/gems/ruby_figlet-0.6.1/lib/ruby_figlet'
require_relative 'lib/chess'
require_relative 'lib/process_data'
require_relative 'lib/ai'

using RubyFiglet # For String.new(...).art / .art! Moneky Patches
include ProcessData



if Dir.exist?('saved') && Dir.entries('saved').size > 2
  puts "\n0: Почати нову гру\n1: Завантажити збережену гру"
  choice = get_input(2, [0, 1])
else
  choice = 0
end

# Start a new game
if choice.zero?
  puts "\n0: Людина проти Людини\n1: Людина проти ШІ"
  game_type = get_input(2, [0, 1])

  if game_type == 1
    puts "\nСкладність\n0: Дуже легко\n1: Легко\n2: Середня"
    difficulty = get_input(2, [0, 1, 2])
  end

  puts "\nІм'я Гравця 1"
  player1 = get_input(2)

  if game_type.zero?
    puts "\nІм'я Гравця 2"
    player2 = get_input(2)
  else
    player2 = AI.new(difficulty)
  end

  game = Chess.new(player1, player2)
  system 'clear'

  # Set new file to be used for saving the game
  time = Time.now.strftime('%Hh%M-%d-%m-%Y')
  player2_name = player2.instance_of?(AI) ? "ШІ" : player2
  filename = "saved/#{player1}-#{player2_name}-#{time}.yaml"

# Load a game from saved games
else
  puts "Завантаження збережених ігор...\nВиберіть зі збережених ігор: "
  filename = choose_saved_game { |game_options| get_input(2, game_options) }
  filename = "saved/#{filename}"
  game = load_game(filename)

  system 'clear'
end

while game.checkmate? == false
  puts ''
  game.to_s
  puts "Ходи: #{game.all_moves.join(', ')}"
  print 'Захоплені: '

  game.captured.each do |capture|
    print "#{capture.class}(#{capture.type})"
    print ', ' unless capture == game.captured[-1]
  end
  puts ''

  puts "\nШах!" if game.check?
  
  if game.current_player[:name].instance_of?(AI)
    print 'Хід машини: '
    input = game.machine.move(game.all_pieces, game.grid)
    print input
    sleep 2
  else
    print "\n#{game.current_player[:name]} (#{game.current_player[:pieces]}) хід "
    print "('допомога' для інструкцій): "
    input = get_input(2)
  end

  game.move_piece(input)
  save_game(game, filename)
  system 'clear'
end

File.delete(filename) if File.exist?(filename)

game.to_s
puts 'Мат!'
if game.next_player[:name].instance_of?(AI)
  puts "Машина перемогла!"
else
  puts "#{game.next_player[:name]} переміг!"
end
# frozen_string_literal: true

require 'yaml'

module ProcessData
  def save_game(game, filename)
    Dir.mkdir('saved') unless Dir.exist?('saved')
    dumpfile = Psych.dump(game)
    File.write(filename, dumpfile)
  end

  # Choose from saved games, return filename if exists, return nil if it does not
  def choose_saved_game
    options = []
    saved_games = Dir.entries('saved')[2..-1]

    saved_games.each_with_index do |filename, idx|
      puts "#{idx}: #{filename}"
      options << idx
    end
    choose_file = yield(options)
    saved_games[choose_file]
  end

  def load_game(filename)
    Psych.load_file(
      filename
    )
  end

  def get_input(lang, options = ' ')
    yield if block_given?
    while true
      input = gets.chomp.strip
      if %w[quit end exit sair вихід].include?(input.downcase)
        puts 'Вашу гру було збережено,'
        abort('Вихід з гри...')

      # prints insturctions
      elsif input.downcase == 'help' || input.downcase == 'ajuda' || input.downcase == 'допомога'
        puts help

        # Check if theres only letters in the string if options are string
      elsif options == ' '
        break

      # Check if string only contains an integer and its the correct type
      elsif options != ' ' && input !~ /\D/
        input = input.to_i
        break if options.include?(input)

        print "Опції: #{options} "
      # Ask for a valid input type
      else
        print 'Недійсний аргумент. '
      end
    end
    input
  end

  def help
    "\nK: Король, Q: Ферзь, B: Слон, R: Тура, N: Кінь, P: Пішак\n"\
    "x: Захоплення, =: Перетворення на , +: Шах, #: Мат\n"\
    "\nОсь кілька прикладів ходів:\n     e4 | Пішак (P опущено) на e4\n    Nc4 | Кінь на c4\n   "\
    "Qd7+ | Ферзь на d7, + означає шах\n  Kxb5# | Король захоплює на b5, # означає мат\n   "\
    "exf6 | Пішак (зі стовпця e) захоплює на f6\n   g8=Q | Пішак на g8 і перетворюється на Ферзя"
  end
end
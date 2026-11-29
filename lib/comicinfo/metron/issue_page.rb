require 'uri'

module ComicInfo
  class Metron
    # An issue's page on Metron's site, such as https://metron.cloud/issue/saga-2012-1/
    #
    # Metron addresses issue pages by a slug, which its API can't look up. The slug ends with the
    # issue's number and starts with its series' name, so those are searched for, and the issue whose
    # page this is is picked from what's found.
    class IssuePage
      HOST = 'metron.cloud'.freeze

      # The page's last path part, such as "saga-2012-1", or nil when the URL isn't a Metron issue page
      attr_reader :slug

      def initialize url
        @slug = slug_in url.to_s
      end

      # Whether the URL is a Metron issue page
      def valid? = !slug.nil?

      # The issue's number, the slug's last word
      def number = words.last

      # The series' words to search for, one at a time, most telling first: the longest, with years
      # and other numbers last.
      #
      # A word may not be searchable as it is: "wildeys" is how "Wildey's" is written in a slug.
      def search_words
        lettered, numbers = series_words.partition { it.match?(/[[:alpha:]]/) }
        longest = lettered.sort_by.with_index { |word, index| [-word.length, index] }

        longest + numbers
      end

      # Whether an issue in the series named series could have this page, by its slug starting with
      # the series' name
      def could_be? series:
        series_slug = slug_for series

        slug.start_with? "#{series_slug}-"
      end

      private

      # The slug's words, split at its hyphens
      def words = slug.split('-').reject(&:empty?)

      # The slug's words but the number: the series' name, and sometimes a year
      def series_words = words[...-1]

      # The slug in an issue page's URL, metron.cloud/issue/ then the slug, or nil
      def slug_in url
        page = URI.parse url
        return unless page.host == HOST

        path_parts = page.path.split('/').reject(&:empty?)
        return unless path_parts.length == 2 && path_parts.first == 'issue'

        page_slug  = path_parts.last
        slug_words = page_slug.split('-').reject(&:empty?)
        page_slug if slug_words.length >= 2
      rescue URI::InvalidURIError
        nil
      end

      # The text as a slug, as Metron writes its page addresses: lowercase ASCII letters and digits,
      # with words joined by hyphens. Accented letters lose their accents.
      def slug_for text
        decomposed = text.to_s.unicode_normalize(:nfkd).downcase
        kept       = decomposed.delete '^a-z0-9 -'

        kept.tr('-', ' ').split.join '-'
      end
    end
  end
end

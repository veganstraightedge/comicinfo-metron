require 'comicinfo'
require_relative 'metron/client'
require_relative 'metron/errors'
require_relative 'metron/found_issue'
require_relative 'metron/issue_page'
require_relative 'metron/version'

module ComicInfo
  # Looks up comic details in Metron, https://metron.cloud
  #
  #   metron  = ComicInfo::Metron.new token: token, user_agent: 'MyApp/1.0'
  #   matches = metron.matches issue
  #   found   = metron.issue matches.first
  #   updated = issue.with_blanks_filled_from found
  #
  # Whatever shows Metron's data credits and links back to it. Requests are made with a Metron
  # account's API token.
  class Metron
    BASE_URL = 'https://metron.cloud/api/'.freeze

    # How many of a page's words are searched for, at most, before it isn't found
    SEARCHES_PER_PAGE = 3

    # - token: the account's Metron API token
    # - user_agent: names the app, such as "MyApp/1.0"
    # - base_url: where the API is, for testing against a server of your own
    # - recorder: is handed each response Metron answers with, such as comicinfo-local's, to keep
    def initialize token:, user_agent:, base_url: BASE_URL, recorder: nil
      @client = Client.new(base_url:, recorder:, token:, user_agent:)
    end

    def name     = 'Metron'
    def home_url = 'https://metron.cloud/'

    # What the issue still needs before it can be searched for, or nil
    def missing_details issue
      return if present(issue.series) && present(issue.number)

      'Metron needs a Series and a Number to search for.'
    end

    # The issues with the issue's number in every series whose name contains its series, best first.
    #
    # When the issue has a year, only issues with a cover dated that year are asked for.
    def matches issue
      cover_year = issue.year if issue.year.to_i.positive?
      found      = client.find_issues cover_year:, number: present(issue.number), series: present(issue.series)
      matches    = found.map { match_for it }

      issue.rank matches
    end

    # Everything Metron knows about the match's issue, as a ComicInfo::Issue
    def issue match
      id = Integer match.id, 10, exception: false
      raise InvalidIssueIDError, match.id unless id

      found = client.issue id

      FoundIssue.new(issue: found).to_issue
    end

    # Everything Metron knows about the issue whose Metron page is url, such as
    # https://metron.cloud/issue/saga-2012-1/, as a ComicInfo::Issue, or nil for any other URL.
    #
    # Metron's API can't look up a page's slug, so the issues with its number in series named like
    # it are searched for, one of the series' words at a time, and the one whose page is url is kept.
    # It raises NoIssueError when none of them is.
    def issue_at url
      page = IssuePage.new url
      return unless page.valid?

      found = issue_on page
      raise NoIssueError, url unless found

      found
    end

    private

    attr_reader :client

    # The issue whose page is page, or nil when none of the candidates is
    def issue_on page
      candidates_for(page).each do |candidate|
        next unless page.could_be? series: candidate.dig(:series, :name).to_s

        found         = client.issue candidate[:id]
        resource_page = IssuePage.new found[:resource_url]
        return FoundIssue.new(issue: found).to_issue if resource_page.slug == page.slug
      end

      nil
    end

    # The issues found by the first of the page's words that finds any.
    #
    # Every series named like the page's has each of its words, so the first word that finds any
    # issues finds this one, if Metron has it.
    def candidates_for page
      page.search_words.first(SEARCHES_PER_PAGE).each do |word|
        found = client.find_issues number: page.number, series: word
        return found unless found.empty?
      end

      []
    end

    # One issue from the issue list as a match.
    #
    # Metron's issue pages are addressed by a slug, which the list doesn't have, so it has no site URL.
    def match_for found
      series     = found.dig(:series, :name) || ''
      heading    = present(found[:issue]) || "#{series} ##{found[:number]}"
      cover_date = "Cover date #{present(found[:cover_date]) || 'unknown'}"

      Match.new cover_date: found[:cover_date],
                details:    cover_date,
                heading:,
                id:         found[:id].to_s,
                number:     found[:number],
                series:
    end

    # The text, trimmed, or nil when it's blank
    def present text
      trimmed = text.to_s.strip

      trimmed unless trimmed.empty?
    end
  end
end

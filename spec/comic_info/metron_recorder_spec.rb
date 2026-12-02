RSpec.describe ComicInfo::Metron do
  subject(:metron) do
    described_class.new base_url:   base_url,
                        recorder:   recorded,
                        token:      MetronServer::TOKEN,
                        user_agent: MetronServer::USER_AGENT
  end

  let(:base_url) { RSpec.configuration.metron_server.base_url }
  let(:issue)    { ComicInfo.load fixture_path('saga_1.xml') }
  let(:recorded) { RecordedResponses.new }

  it 'hands the recorder each response, parsed, with its URL' do
    match = metron.matches(issue).first
    metron.issue match

    expect(recorded.urls).to eq ["#{base_url}issue/?number=1&series_name=Saga", "#{base_url}issue/31660/"]
    expect(recorded.all.last.body.dig(:series, :name)).to eq 'Saga'
  end

  it 'hands it nothing when Metron refuses' do
    wrong_token = described_class.new base_url:, recorder: recorded, token: 'wrong', user_agent: MetronServer::USER_AGENT

    expect { wrong_token.matches issue }.to raise_error ComicInfo::Metron::HTTPError
    expect(recorded.all).to be_empty
  end
end

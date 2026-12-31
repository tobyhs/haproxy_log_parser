require 'haproxy_log_parser'

RSpec.describe HAProxyLogParser do
  let(:lines) do
    Hash[
      IO.readlines(File.join(__dir__, 'sample.log')).
        map { |line| line.split(',', 2) }
    ]
  end

  describe '.parse' do
    it 'parses the good1 case correctly' do
      entry = HAProxyLogParser.parse(lines['good1'])
      expect(entry).to have_attributes(
        client_ip: '10.0.8.2',
        client_port: 34028,
        accept_date: Time.local(2011, 8, 9, 20, 30, 46, 429),
        frontend_name: 'proxy-out',
        ssl?: true,
        backend_name: 'proxy-out',
        server_name: 'cache1',
        t_req: 1,
        tw: 0,
        tc: 2,
        t_res: 126,
        ta: 128,
        status_code: 301,
        bytes_read: 223,
        captured_request_cookie: {},
        captured_response_cookie: {},
        termination_state: 'LR--',
        actconn: 617,
        feconn: 523,
        beconn: 336,
        srv_conn: 168,
        retries: 0,
        srv_queue: 0,
        backend_queue: 0,
        captured_request_headers: ['www.sytadin.equipement.gouv.fr', '', 'http://trafic.1wt.eu/'],
        captured_response_headers: ['Apache', '230', '', '', 'http://www.sytadin.'],
        http_request: 'GET / HTTP/1.1',
      )
    end

    it 'parses the good2 case correctly' do
      entry = HAProxyLogParser.parse(lines['good2'])
      expect(entry).to have_attributes(
        client_ip: '192.168.1.215',
        client_port: 50679,
        accept_date: Time.local(2012, 5, 21, 1, 35, 46, 146),
        frontend_name: 'webapp',
        ssl?: false,
        backend_name: 'webapp_backend',
        server_name: 'web09',
        t_req: 27,
        tw: 0,
        tc: 1,
        t_res: 0,
        ta: 217,
        status_code: 200,
        bytes_read: 1367,
        captured_request_cookie: {'session' => 'abc'},
        captured_response_cookie: {'session' => 'xyz'},
        termination_state: '----',
        actconn: 600,
        feconn: 529,
        beconn: 336,
        srv_conn: 158,
        retries: 0,
        srv_queue: 0,
        backend_queue: 0,
        captured_request_headers: ['|| {5F41}', 'http://google.com/', ''],
        captured_response_headers: [],
        http_request: 'GET /images/image.gif HTTP/1.1',
      )
    end

    IO.readlines(File.join(__dir__, 'test_ips.log'), chomp: true).each do |test_ip|
      it "parses generic case with test IP #{test_ip} correctly" do
        entry = HAProxyLogParser.parse(lines['generic_ip_test'].sub(/IPADDRESS/, test_ip))
        expect(entry).to have_attributes(
          client_ip: test_ip,
          client_port: 50679,
          accept_date: Time.local(2012, 5, 21, 1, 35, 46, 146),
          frontend_name: 'webapp',
          ssl?: false,
          backend_name: 'webapp_backend',
          server_name: 'web09',
          t_req: 27,
          tw: 0,
          tc: 1,
          t_res: 0,
          ta: 217,
          status_code: 200,
          bytes_read: 1367,
          captured_request_cookie: {'session' => 'abc'},
          captured_response_cookie: {'session' => 'xyz'},
          termination_state: '----',
          actconn: 600,
          feconn: 529,
          beconn: 336,
          srv_conn: 158,
          retries: 0,
          srv_queue: 0,
          backend_queue: 0,
          captured_request_headers: ['|| {5F41}', 'http://google.com/', ''],
          captured_response_headers: [],
          http_request: 'GET /images/image.gif HTTP/1.1',
        )
      end
    end

    it 'parses connection error lines correctly' do
      entry = HAProxyLogParser.parse(lines['error1'])
      expect(entry).to have_attributes(
        client_ip: '127.0.0.1',
        client_port: 56059,
        accept_date: Time.local(2012, 12, 3, 17, 35, 10, 380),
        frontend_name: 'frt',
        bind_name: 'f1',
        message: 'Connection error during SSL handshake',
      )
    end

    it 'raises ParseError if the line is invalid' do
      line = 'Aug  9 20:30:46 localhost haproxy[2022]: '
      expect { HAProxyLogParser.parse(line) }.
        to raise_error(HAProxyLogParser::ParseError)
    end
  end
end

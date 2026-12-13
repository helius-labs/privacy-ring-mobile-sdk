import 'package:http/http.dart' as http;
import 'package:spr_mobile/spr_mobile.dart';

/// The application's own networking stack as the wallet's transport: here
/// `package:http`, which follows redirects, with a timeout and a log of what
/// it sent. Pass [send] as the `transport` of `SprWallet.open`.
class AppTransport {
  final _client = http.Client();

  /// Method and path of each request sent; the query, which holds the API
  /// key, is left out.
  final sent = <String>[];

  Future<TransportResponse> send(TransportRequest request) async {
    final clock = Stopwatch()..start();
    final url = Uri.parse(request.url);
    sent.add('${request.method} ${url.path}');
    // The wallet's bound, which covers the whole request, body included.
    final timeout = Duration(milliseconds: request.timeoutMs);
    final response = await _client
        .send(
          http.Request(request.method, url)
            ..headers.addAll(request.headers)
            ..bodyBytes = request.body,
        )
        .timeout(timeout);
    try {
      final body = http.ByteStream(response.stream.timeout(timeout)).toBytes();
      return TransportResponse(
        status: response.statusCode,
        headers: response.headers,
        body: await body.timeout(timeout - clock.elapsed),
      );
    } catch (error) {
      // The server has the request, and a proof request must not be sent
      // twice: the wallet does not send it again after this.
      throw TransportResponseLost(response.statusCode, error);
    }
  }

  void close() => _client.close();
}

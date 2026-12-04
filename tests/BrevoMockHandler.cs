// Handler HTTP simulado para las pruebas BREVO-H02. Nunca contacta a Brevo.
using System;
using System.Net;
using System.Net.Http;
using System.Threading;
using System.Threading.Tasks;

public class BrevoMockHandler : HttpMessageHandler
{
    public int Calls;
    public HttpMethod LastMethod;
    public Uri LastUri;
    public string LastApiKey;
    public bool LastHasAuthorization;
    public string LastAccept;
    public string LastContentType;
    public string LastBody;
    public HttpStatusCode Status = (HttpStatusCode)201;
    public string ResponseBody = "{\"messageId\":\"<202612041200.123456789@smtp-relay.mailin.fr>\"}";
    public string Location;
    public string Throw;

    protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken cancellationToken)
    {
        Calls++;
        LastMethod = request.Method;
        LastUri = request.RequestUri;
        System.Collections.Generic.IEnumerable<string> values;
        LastApiKey = request.Headers.TryGetValues("api-key", out values) ? string.Join(",", values) : null;
        LastHasAuthorization = request.Headers.Authorization != null;
        LastAccept = request.Headers.Accept.ToString();
        LastContentType = request.Content == null ? null : request.Content.Headers.ContentType.MediaType;
        LastBody = request.Content == null ? null : await request.Content.ReadAsStringAsync();

        if (Throw == "timeout") { throw new TaskCanceledException("simulated timeout"); }
        if (Throw == "network") { throw new HttpRequestException("simulated network failure"); }

        var response = new HttpResponseMessage(Status) { Content = new StringContent(ResponseBody ?? string.Empty) };
        if (Location != null) { response.Headers.Location = new Uri(Location); }
        return response;
    }
}

# Security Policy

## Scope

Hadara is a data library with a small command-line program.

- **The library** answers queries over fixed data. The caller supplies the buffers and says how many
  entries they hold; writing past that is a bug to report.
- **`hadara serve`** is an HTTP server without authentication or encryption. It prints a `localhost`
  address but listens on every interface, so a firewall or a reverse proxy decides who can reach it.
  It only reads: the data is compiled in, and no request changes it. It serves one request at a time.
- **`hadara ask`** sends the question and a culture's context over plain HTTP to port 8088, or the
  port given, of 127.0.0.1. It does not check what answers there.

## Reporting

Report vulnerabilities to robert.maccracken@gmail.com.

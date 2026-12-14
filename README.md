# CsvKit

CsvKit is Tateeda's fork of [CsvHelper 34.1.0](https://github.com/JoshClose/CsvHelper): a CSV reader and
writer for .NET, built for speed. The reader parses UTF-8 directly with SIMD and exposes fields as zero-copy
spans; the writer produces strict RFC 4180 output and formats numbers straight into a UTF-8 buffer. It runs on
.NET 10 and .NET 8, and on .NET Framework 4.7+ and .NET Standard 2.0/2.1 through the same portable scanner.

## Why this fork exists

The fork gives Tateeda a copy it can version, patch and ship independently of the upstream release cadence,
targeting .NET 10 first. The reader, the writer and the source generator are the upstream code: no behavior has
been changed, only the product name, the package metadata, the strong-name key and the build.

## What is renamed

| Upstream | CsvKit |
| --- | --- |
| `CsvHelper` namespace and assembly | `CsvKit` |
| `CsvHelper` NuGet package | `CsvKit` |
| `CsvHelper.Linq` namespace, assembly and package | `CsvKit.Linq` |
| `CsvHelper.Generators` namespace and assembly | `CsvKit.Generators` |
| `CsvHelperSource`, `CsvHelperVariants` (benchmark helpers) | `CsvKitSource`, `CsvKitVariants` |

Type names that do not contain the product name are unchanged, `CsvConfiguration`, `CsvReader`, `CsvWriter`,
`CsvRecordAttribute`, `CsvFormatException`, `CsvMode` and the rest. CsvHelper 34.1 does not define a
`CsvHelperException`; its exceptions are `CsvFormatException` and `CsvValidationException`.

The CsvHelper `Name` attribute is replaced with `[CsvColumn("Item(Product/Service)")]` in CsvKit.

## Install

```
dotnet add package CsvKit
```

For the LINQ query provider:

```
dotnet add package CsvKit.Linq
```

## Getting started

The API is the same as CsvHelper 34.1 apart from the namespace: replace `using CsvHelper;` with `using CsvKit;`
and keep your code.

Reading:

```csharp
using CsvKit;

using var reader = CsvReader.FromFile("data.csv");        // or Create(stream), Create(byte[]), FromText(string)
int price = reader.GetFieldIndex("Price");
while (reader.Read())
{
    string name = reader.GetString(0);
    decimal value = reader.Parse<decimal>(price);
    ReadOnlySpan<byte> raw = reader.GetSpan(2);           // UTF-8, already unquoted and unescaped
}
```

Reading records into objects, with the source generator that ships in the package:

```csharp
using CsvKit;

[CsvRecord]
public partial class Order
{
    public string Id { get; set; } = "";
    [CsvColumn("Unit Price")]
    public decimal Price { get; set; }
    [CsvColumn(Optional = true)]
    public int? Quantity { get; set; }
}

using var reader = CsvReader.FromFile("orders.csv");
foreach (Order order in reader.GetRecords<Order>()) { }
```

Writing:

```csharp
using CsvKit;

using var writer = CsvWriter.ToFile("out.csv");           // or Create(stream), Create(TextWriter)
writer.WriteHeader("Id", "Name", "Price", "When");
foreach (var item in items)
{
    writer.WriteField(item.Id);
    writer.WriteField(item.Name);
    writer.WriteField(item.Price);
    writer.WriteField(item.Timestamp);
    writer.EndRecord();
}
```

`writer.WriteRecords(orders)` writes the records of a `[CsvRecord]` type with its header.

## Compatibility

| Target | Used by | Scanner |
| --- | --- | --- |
| `net10.0` | .NET 10 and later | SIMD: AVX-512, AVX2 or 128-bit vectors |
| `net8.0` | .NET 8 and 9 | SIMD, without the AVX-512 VBMI2 compress |
| `net47` | .NET Framework 4.7 and later | 64-bit integer scanner |
| `netstandard2.1` | .NET Core 3.0 to 7, Mono, Unity 2021.2 and later | 64-bit integer scanner |
| `netstandard2.0` | everything else, Unity before 2021.2 | 64-bit integer scanner |

Every build reads and writes the same CSV. The full upstream test suite runs on .NET 10, on .NET 8 and on
.NET Framework 4.8 (which runs the `net47` build).

## Building from source

PowerShell 7 is required for the scripts. The build needs a git repository with at least one commit, because
versioning uses [MinVer](https://github.com/adamralph/minver) and tags use the `v` prefix.

```ps
.\Build.ps1    # dotnet test -c Release, then dotnet pack into artifacts/
```

`.\Push.ps1` uploads the packages in `artifacts/` to `NUGET_URL` with `NUGET_API_KEY` when both are set.

## License and attribution

CsvKit is a modified fork of CsvHelper, copyright (c) Josh Close and the CsvHelper contributors. Upstream is dual
licensed under MS-PL and Apache-2.0; this fork is distributed under the Apache License, Version 2.0. The upstream
license text is kept unchanged in [LICENSE.txt](LICENSE.txt), and [NOTICE](NOTICE) records the origin of the code
and lists the changes made in this fork. The Apache License, Version 2.0 text that CsvKit is distributed under is
in [LICENSE](LICENSE).

Upstream project: <https://github.com/JoshClose/CsvHelper>

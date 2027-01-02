using System.Security.Cryptography;
using System.Text;

var app = WebApplication.Create(args);
app.MapGet("/", () => "Atelier DevOps");
app.MapGet("/empreinte", (string texte) => Convert.ToHexString(MD5.HashData(Encoding.UTF8.GetBytes(texte))));
app.Run();
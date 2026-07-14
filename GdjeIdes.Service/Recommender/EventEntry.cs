using Microsoft.ML.Data;

namespace GdjeIdes.Service.Recommender;

public class EventEntry
{
    [KeyType(count: 1_000_000)]
    public uint KorisnikId { get; set; }

    [KeyType(count: 1_000_000)]
    public uint DogadjajId { get; set; }

    public float Label { get; set; }
}

public class EventPrediction
{
    public float Label;
    public float Score;
}

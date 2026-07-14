using GdjeIdes.Model.DTOs;
using GdjeIdes.Model.Requests;
using GdjeIdes.Model.SearchObjects;

namespace GdjeIdes.Service.Interfaces;

public interface IOrganizatoriService : ICRUDService<OrganizatorDTO, OrganizatoriSearchObject, OrganizatoriUpsertRequest, OrganizatoriUpsertRequest>
{
}

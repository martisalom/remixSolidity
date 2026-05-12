// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract SistemaReserves {

    address public admin;
    uint256 public totalEspais;
    uint256 public totalReserves;
    uint256 public tarifaDiaria = 0.01 ether;

    struct Espai {
        uint256 id;
        string nom;
        uint256 capacitat;
        bool disponible;
        address propietari;
    }

    struct Reserva {
        uint256 id;
        uint256 espaiId;
        address usuari;
        uint256 dataInici;
        uint256 dataFi;
        bool activa;
    }

  
    mapping(uint256 => Espai) public espais;
    mapping(uint256 => Reserva) public reserves;
    mapping(address => uint256[]) public reservesPerUsuari;


    uint256[] public llistaEspaisIds;


    event EspaiCreat(uint256 indexed espaiId, string nom);
    event ReservaFeta(
        uint256 indexed reservaId,
        uint256 indexed espaiId,
        address indexed usuari
    );
    event ReservaCancelada(uint256 indexed reservaId);

    constructor() {
        admin = msg.sender;
    }

    // MODIFIERS
    modifier nomesAdmin() {
        require(msg.sender == admin, "No es admin");
        _;
    }


    // Crear espais


    function crearEspai( string memory nom, uint256 capacitat) public nomesAdmin{
        require(bytes(nom).length > 0, "Nom buit");
        require(capacitat > 0, "Capacitat invalida");

        totalEspais++;

        espais[totalEspais] = Espai({
            id: totalEspais,
            nom: nom,
            capacitat: capacitat,
            disponible: true,
            propietari: msg.sender
        });

        llistaEspaisIds.push(totalEspais);

        emit EspaiCreat(totalEspais, nom);
    }


    // Reservar espai


    function reservarEspai( uint256 espaiId, uint256 diesReserva) public payable {
        require(espaiId > 0 && espaiId <= totalEspais, "Espai invalid");

        require(espais[espaiId].disponible, "Espai no disponible");

        require(diesReserva > 0, "Minim 1 dia");

        uint256 costTotal = tarifaDiaria * diesReserva;

        require(msg.value >= costTotal, "Ether insuficient");

        totalReserves++;

        uint256 dataInici = block.timestamp;
        uint256 dataFi = block.timestamp + (diesReserva * 1 days);

        require(dataFi > dataInici, "Dates invalides");

        reserves[totalReserves] = Reserva({
            id: totalReserves,
            espaiId: espaiId,
            usuari: msg.sender,
            dataInici: dataInici,
            dataFi: dataFi,
            activa: true
        });

        // Guardar reserva per usuari
        reservesPerUsuari[msg.sender].push(totalReserves);

        // Marcar espai com ocupat
        espais[espaiId].disponible = false;

        emit ReservaFeta(
            totalReserves,
            espaiId,
            msg.sender
        );
    }


    // Cancel.lar reserva


    function cancellarReserva(uint256 reservaId) public {

        Reserva storage reserva = reserves[reservaId];

        require(reserva.activa, "Reserva no activa");

        require(reserva.usuari == msg.sender, "No ets el propietari");

        reserva.activa = false;

        // Tornar espai disponible
        espais[reserva.espaiId].disponible = true;

        emit ReservaCancelada(reservaId);
    }

    // Obtenir reserves usuaris

    function obtenirReservesUsuari() public view returns (uint256[] memory) {
        return reservesPerUsuari[msg.sender];
    }


    // Obtenir espa

    function obtenirEspaisDisponibles() public view returns (uint256[] memory ids, string[] memory noms, uint256[] memory capacitats){
        uint256 comptador = 0;

        // Comptar disponibles
        for (uint256 i = 0; i < llistaEspaisIds.length; i++) {

            uint256 id = llistaEspaisIds[i];

            if (espais[id].disponible) {
                comptador++;
            }
        }

        // Crear arrays memory
        ids = new uint256[](comptador);
        noms = new string[](comptador);
        capacitats = new uint256[](comptador);

        uint256 index = 0;

        // Omplir arrays
        for (uint256 i = 0; i < llistaEspaisIds.length; i++) {

            uint256 id = llistaEspaisIds[i];

            if (espais[id].disponible) {

                Espai memory e = espais[id];

                ids[index] = e.id;
                noms[index] = e.nom;
                capacitats[index] = e.capacitat;

                index++;
            }
        }

        return (ids, noms, capacitats);
    }


    // Consultar una reserva
 

    function obtenirReserva(uint256 reservaId) public view returns (Reserva memory) {
            return reserves[reservaId];
    }

    // Consultar espai

    function obtenirEspai(uint256 espaiId) public view returns (Espai memory){
        return espais[espaiId];
    }


    // Retirar ether del contacte

    function retirarFons() public nomesAdmin {

    uint256 balance = address(this).balance;

    require(balance > 0, "Sense fons");

    (bool success, ) = payable(admin).call{value: balance}("");

    require(success, "Transferencia fallida");
}
}
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract CalculadoraBasica {

    uint256 public ultimResultat;
    uint256 public historialOperacions;

    // Sumar
   function sumar(uint256 a, uint256 b) public  returns (uint256){

        historialOperacions = historialOperacions +1;
        ultimResultat = a + b;

        return a + b;
   }

   // Restar
   function restar(uint256 a, uint256 b) public returns (uint256) {
        require(a > b, "A es menor a B");

        historialOperacions = historialOperacions + 1;
        ultimResultat = a - b;

        return ultimResultat;
    }

   // Multiplicar
   function multiplicar(uint256 a, uint256 b) public returns (uint256){
    
        historialOperacions = historialOperacions +1;
        ultimResultat = a * b;

        return a * b;
   }

   // Obtenir l'historial de les operacions
   function obtenirHistorial() public view  returns (uint256){

        return historialOperacions;
   }

   // Obtnim l'últim resultat
   function obtenirUltimResultat() public view  returns (uint256){

        return ultimResultat;
   }

   // Resetea l'historial i la darrera operació a 0
   function resetear() public {

        historialOperacions = 0;
        ultimResultat = 0;
   }
        
}
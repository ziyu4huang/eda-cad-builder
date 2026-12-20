from PySpice.Spice.Netlist import Circuit

circuit = Circuit('459')

circuit.R('3', 'ib1', 'ib2', '3.3k')
circuit.R('2', 'ib3', 'ib4', '6.8k')
circuit.R('1', 'vdd', 'vout2', '1.8k')
circuit.R('0', 'vdd', 'vout1', '4.7k')
circuit.M('3', 'vout2', 'vin1', 'ib2', 'vss', 'nmos', l='500n', w='1.92u')
circuit.M('2', 'vout2', 'vin4', 'ib4', 'vss', 'nmos', l='180n', w='1.92u')
circuit.M('1', 'vout1', 'vin3', 'ib3', 'vss', 'nmos', l='250n', w='1.92u')
circuit.M('0', 'vout1', 'vin2', 'ib1', 'vss', 'nmos', l='720n', w='3.84u')


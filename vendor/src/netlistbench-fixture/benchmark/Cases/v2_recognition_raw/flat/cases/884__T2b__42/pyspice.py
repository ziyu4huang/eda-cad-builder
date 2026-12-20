from PySpice.Spice.Netlist import Circuit

circuit = Circuit('884')

circuit.M('1', 'net14', 'vin2', 'ib1', 'vdd', 'pmos', l='1u', w='2.88u')
circuit.M('0', 'net8', 'vin1', 'ib1', 'vdd', 'pmos', l='1u', w='720n')
circuit.M('4', 'vout1', 'net14', 'vss', 'vss', 'nmos', l='250n', w='7.68u')
circuit.M('3', 'net14', 'net8', 'vss', 'vss', 'nmos', l='500n', w='720n')
circuit.M('2', 'net8', 'net8', 'vss', 'vss', 'nmos', l='500n', w='360n')
circuit.C('0', 'vout1', 'net14', '10f')
circuit.R('0', 'vdd', 'vout1', '15k')


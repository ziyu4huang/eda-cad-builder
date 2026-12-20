from PySpice.Spice.Netlist import Circuit

circuit = Circuit('586')

circuit.M('1', 'net13', 'net8', 'vss', 'vss', 'nmos', l='130n', w='2.88u')
circuit.M('0', 'net13', 'net7', 'vss', 'vss', 'nmos', l='500n', w='5.76u')
circuit.C('2', 'vin1', 'net7', '20f')
circuit.C('1', 'vin1', 'net8', '2p')
circuit.C('0', 'net13', 'net18', '50f')
circuit.R('2', 'net7', 'vb1', '470')
circuit.R('1', 'net8', 'vss', '82k')
circuit.R('0', 'net18', 'vss', '22k')
circuit.L('0', 'vdd', 'net13', '22n')


from PySpice.Spice.Netlist import Circuit

circuit = Circuit('1138')

circuit.L('3', 'net22', 'vss', '15n')
circuit.L('2', 'net11', 'net10', '68n')
circuit.L('1', 'vdd', 'net18', '15n')
circuit.L('0', 'vdd', 'net8', '15n')
circuit.C('3', 'vdd', 'net22', '200f')
circuit.C('2', 'net10', 'vss', '500f')
circuit.C('1', 'net11', 'net10', '2p')
circuit.C('0', 'net18', 'net8', '5p')
circuit.M('3', 'ib1', 'ib1', 'vss', 'vss', 'nmos', l='500n', w='480n')
circuit.M('2', 'net10', 'ib1', 'vss', 'vss', 'nmos', l='180n', w='5.76u')
circuit.M('1', 'net18', 'net8', 'net11', 'vss', 'nmos', l='250n', w='1.92u')
circuit.M('0', 'net8', 'net18', 'net11', 'vss', 'nmos', l='500n', w='5.76u')


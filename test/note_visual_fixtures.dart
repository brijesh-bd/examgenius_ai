// Realistic note figures (same JSON the backend stores, schema v2).

const processStates = {
  'kind': 'diagram',
  'v': 2,
  'title': 'Figure 1: Process State Transition Diagram',
  'layout': 'top_to_bottom',
  'nodes': [
    {'id': 'new', 'label': 'New', 'description': 'Being created'},
    {'id': 'ready', 'label': 'Ready', 'description': 'Waiting for CPU'},
    {'id': 'running', 'label': 'Running', 'description': 'Executing'},
    {'id': 'waiting', 'label': 'Waiting', 'description': 'Waiting for I/O'},
    {'id': 'terminated', 'label': 'Terminated', 'shape': 'stadium'},
  ],
  'edges': [
    {'from': 'new', 'to': 'ready', 'label': 'Admitted'},
    {'from': 'ready', 'to': 'running', 'label': 'Dispatch'},
    {'from': 'running', 'to': 'ready', 'label': 'Interrupt'},
    {'from': 'running', 'to': 'waiting', 'label': 'I/O wait'},
    {'from': 'waiting', 'to': 'ready', 'label': 'I/O done'},
    {'from': 'running', 'to': 'terminated', 'label': 'Exit'},
  ],
  'caption': 'Five-state process model',
  'explanation': 'A process moves between states on scheduling and I/O events.',
};

const pageFault = {
  'kind': 'flowchart',
  'v': 2,
  'title': 'Figure 2: Handling a memory reference',
  'nodes': [
    {'id': 's', 'label': 'CPU references a page', 'role': 'start'},
    {'id': 'tlb', 'label': 'Entry in TLB?', 'role': 'decision'},
    {'id': 'pt', 'label': 'Page in memory?', 'role': 'decision'},
    {'id': 'disk', 'label': 'Load page from disk', 'role': 'io'},
    {'id': 'upd', 'label': 'Update page table and TLB', 'role': 'process'},
    {'id': 'e', 'label': 'Access the frame', 'role': 'end'},
  ],
  'edges': [
    {'from': 's', 'to': 'tlb'},
    {'from': 'tlb', 'to': 'e', 'label': 'Hit'},
    {'from': 'tlb', 'to': 'pt', 'label': 'Miss'},
    {'from': 'pt', 'to': 'upd', 'label': 'Yes'},
    {'from': 'pt', 'to': 'disk', 'label': 'No (page fault)'},
    {'from': 'disk', 'to': 'upd'},
    {'from': 'upd', 'to': 'e'},
  ],
};

const osiModel = {
  'kind': 'diagram',
  'v': 2,
  'title': 'Figure 3: OSI reference model',
  'layout': 'top_to_bottom',
  'groups': [
    {'id': 'upper', 'label': 'Upper layers (host)'},
    {'id': 'lower', 'label': 'Lower layers (network)'},
  ],
  'nodes': [
    {
      'id': 'l7',
      'label': '7. Application',
      'description': 'HTTP, FTP, SMTP',
      'group': 'upper',
    },
    {
      'id': 'l6',
      'label': '6. Presentation',
      'description': 'Encryption, encoding',
      'group': 'upper',
    },
    {
      'id': 'l5',
      'label': '5. Session',
      'description': 'Dialog control',
      'group': 'upper',
    },
    {
      'id': 'l4',
      'label': '4. Transport',
      'description': 'TCP, UDP',
      'group': 'upper',
    },
    {
      'id': 'l3',
      'label': '3. Network',
      'description': 'IP, routing',
      'group': 'lower',
    },
    {
      'id': 'l2',
      'label': '2. Data Link',
      'description': 'MAC, frames',
      'group': 'lower',
    },
    {
      'id': 'l1',
      'label': '1. Physical',
      'description': 'Bits on the medium',
      'group': 'lower',
    },
  ],
  'edges': [
    {'from': 'l7', 'to': 'l6', 'label': 'Data'},
    {'from': 'l6', 'to': 'l5'},
    {'from': 'l5', 'to': 'l4'},
    {'from': 'l4', 'to': 'l3', 'label': 'Segments'},
    {'from': 'l3', 'to': 'l2', 'label': 'Packets'},
    {'from': 'l2', 'to': 'l1', 'label': 'Frames'},
  ],
};

const compilerPhases = {
  'kind': 'diagram',
  'v': 2,
  'title': 'Figure 4: Phases of a compiler',
  'layout': 'left_to_right',
  'nodes': [
    {'id': 'src', 'label': 'Source code', 'shape': 'parallelogram'},
    {'id': 'lex', 'label': 'Lexical analysis'},
    {'id': 'syn', 'label': 'Syntax analysis'},
    {'id': 'sem', 'label': 'Semantic analysis'},
    {'id': 'icg', 'label': 'Intermediate code'},
    {'id': 'opt', 'label': 'Optimisation'},
    {'id': 'cg', 'label': 'Code generation'},
    {'id': 'st', 'label': 'Symbol table', 'shape': 'cylinder'},
  ],
  'edges': [
    {'from': 'src', 'to': 'lex', 'label': 'chars'},
    {'from': 'lex', 'to': 'syn', 'label': 'tokens'},
    {'from': 'syn', 'to': 'sem', 'label': 'parse tree'},
    {'from': 'sem', 'to': 'icg'},
    {'from': 'icg', 'to': 'opt'},
    {'from': 'opt', 'to': 'cg'},
    {'from': 'lex', 'to': 'st', 'direction': 'both'},
  ],
};

const hindiStates = {
  'kind': 'diagram',
  'v': 2,
  'title': 'चित्र 5: प्रक्रिया अवस्था आरेख',
  'nodes': [
    {'id': 'new', 'label': 'नई (New)'},
    {
      'id': 'ready',
      'label': 'तैयार (Ready)',
      'description': 'CPU की प्रतीक्षा',
    },
    {'id': 'running', 'label': 'चल रही (Running)'},
  ],
  'edges': [
    {'from': 'new', 'to': 'ready', 'label': 'प्रवेश'},
    {'from': 'ready', 'to': 'running', 'label': 'डिस्पैच'},
    {'from': 'running', 'to': 'ready', 'label': 'व्यवधान'},
  ],
};

const vtGraph = {
  'kind': 'graph',
  'v': 2,
  'title': 'Figure 6: Velocity–time graph (uniform acceleration)',
  'xLabel': 'Time t (s)',
  'yLabel': 'Velocity v (m/s)',
  'curves': [
    {
      'name': 'v = 2t',
      'points': [
        {'x': 0, 'y': 0},
        {'x': 2, 'y': 4},
        {'x': 4, 'y': 8},
        {'x': 6, 'y': 12},
      ],
    },
  ],
  'caption': 'The slope gives the acceleration (2 m/s²).',
};

const tatFormula = {
  'kind': 'formula',
  'v': 2,
  'title': 'Turnaround time',
  'expression': 'TAT = CT − AT',
  'variables': [
    {'symbol': 'TAT', 'meaning': 'Turnaround time', 'unit': 'ms'},
    {'symbol': 'CT', 'meaning': 'Completion time', 'unit': 'ms'},
    {'symbol': 'AT', 'meaning': 'Arrival time', 'unit': 'ms'},
  ],
};

const tcpUdp = {
  'kind': 'table',
  'v': 2,
  'title': 'Table 1: TCP vs UDP',
  'columns': ['Feature', 'TCP', 'UDP'],
  'rows': [
    {
      'cells': ['Connection', 'Connection-oriented', 'Connectionless'],
    },
    {
      'cells': ['Reliability', 'Guaranteed delivery', 'Best effort'],
    },
    {
      'cells': ['Use', 'Web, e-mail', 'Video, DNS'],
    },
  ],
};

const burstChart = {
  'kind': 'chart',
  'v': 2,
  'title': 'Figure 7: CPU burst times (Example 1)',
  'chartType': 'bar',
  'dataKind': 'illustrative',
  'unit': 'ms',
  'categories': ['P1', 'P2', 'P3'],
  'series': [
    {
      'name': 'Burst time',
      'data': [24, 3, 3],
    },
  ],
};

const broken = {
  'kind': 'diagram',
  'v': 2,
  'title': 'Broken figure',
  'nodes': [
    {'id': 'a', 'label': 'A'},
  ],
  'edges': [
    {'from': 'a', 'to': 'missing'},
  ],
};

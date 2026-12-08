// Complete ACM journal metadata table extracted verbatim from
// acmart-primary/acmart-tagged.cls (v2.12, lines 998-1459).

#let journals = (
  ACMJCSS: (
    name: "ACM Journal on Computing and Sustainable Societies",
    short: "ACM J. Comput. Sustain. Soc.",
    issn-print: "2834-5533",
    issn-electronic: "2834-5533",
  ),
  CIE: (
    name: "ACM Computers in Entertainment",
    short: "ACM Comput. Entertain.",
    issn-print: "1544-3574",
    issn-electronic: "1544-3574",
  ),
  CSUR: (
    name: "ACM Computing Surveys",
    short: "ACM Comput. Surv.",
    issn-print: "0360-0300",
    issn-electronic: "1557-7341",
  ),
  DGOV: (
    name: "Digital Government: Research and Practice",
    short: "Digit. Gov. Res. Pract.",
    issn-print: "2639-0175",
    issn-electronic: "2639-0175",
  ),
  DLT: (
    name: "Distributed Ledger Technologies: Research and Practice",
    short: "Distrib. Ledger Technol.",
    issn-print: "2769-6472",
    issn-electronic: "2769-6480",
  ),
  DTRAP: (
    name: "Digital Threats: Research and Practice",
    short: "Digit. Threat. Res. Pract.",
    issn-print: "2576-5337",
    issn-electronic: "2576-5337",
  ),
  FAC: (
    name: "Formal Aspects of Computing",
    short: "Form. Asp. Comput.",
    issn-print: "0934-5043",
    issn-electronic: "1433-299X",
  ),
  GAMES: (
    name: "ACM Games: Research and Practice",
    short: "ACM Games",
    issn-print: "2832-5516",
    issn-electronic: "2832-5516",
  ),
  HEALTH: (
    name: "ACM Transactions on Computing for Healthcare",
    short: "ACM Trans. Comput. Healthcare",
    issn-print: "2637-8051",
    issn-electronic: "2637-8051",
  ),
  IMWUT: (
    name: "Proceedings of the ACM on Interactive, Mobile,
    Wearable and Ubiquitous Technologies",
    short: "Proc. ACM Interact. Mob. Wearable Ubiquitous Technol.",
    issn-print: "2474-9567",
    issn-electronic: "2474-9567",
    // acmart-tagged.cls: `\@ACM@screentrue` ("Using screen mode due to ...")
    screen: true,
  ),
  JACM: (
    name: "Journal of the ACM",
    short: "J. ACM",
    issn-print: "0004-5411",
    issn-electronic: "1557-735X",
  ),
  JATS: (
    name: "Journal on Autonomous Transportation Systems",
    short: "ACM J. Auton. Transport. Syst.",
    issn-print: "2833-0528",
    issn-electronic: "2833-0528",
  ),
  JDIQ: (
    name: "ACM Journal of Data and Information Quality",
    short: "ACM J. Data Inform. Quality",
    issn-print: "1936-1955",
    issn-electronic: "1936-1963",
  ),
  JDS: (
    name: "ACM/IMS Journal of Data Science",
    short: "ACM/IMS J. Data Sci.",
    issn-print: "2831-3194",
    issn-electronic: "2831-3194",
  ),
  JEA: (
    name: "ACM Journal of Experimental Algorithmics",
    short: "ACM J. Exp. Algor.",
    issn-print: "1084-6654",
    issn-electronic: "1084-6654",
  ),
  JERIC: (
    name: "ACM Journal of Educational Resources in Computing",
    short: "ACM J. Edu. Resources in Comput.",
    issn-print: "1073-0516",
    issn-electronic: "1073-0516",
  ),
  JETC: (
    name: "ACM Journal on Emerging Technologies in Computing Systems",
    short: "ACM J. Emerg. Technol. Comput. Syst.",
    issn-print: "1550-4832",
    issn-electronic: "1550-4840",
  ),
  JOCCH: (
    name: "ACM Journal on Computing and Cultural Heritage",
    short: "ACM J. Comput. Cult. Herit.",
    issn-print: "1556-4673",
    issn-electronic: "1556-4711",
  ),
  JRC: (
    name: "ACM Journal on Responsible Computing",
    short: "ACM J. Responsib. Comput.",
    issn-print: "2832-0565",
    issn-electronic: "2832-0565",
  ),
  PACMCGIT: (
    name: "Proceedings of the ACM on Computer Graphics and Interactive Techniques",
    short: "Proc. ACM Comput. Graph. Interact. Tech.",
    issn-print: "2577-6193",
    issn-electronic: "2577-6193",
    // acmart-tagged.cls: `\@ACM@screentrue` ("Using screen mode due to ...")
    screen: true,
  ),
  PACMHCI: (
    name: "Proceedings of the ACM on Human-Computer Interaction",
    short: "Proc. ACM Hum.-Comput. Interact.",
    issn-print: "2573-0142",
    issn-electronic: "2573-0142",
    // acmart-tagged.cls: `\@ACM@screentrue` ("Using screen mode due to ...")
    screen: true,
  ),
  PACMMOD: (
    name: "Proceedings of the ACM on Management of Data",
    short: "Proc. ACM Manag. Data",
    issn-print: "2836-6573",
    issn-electronic: "2836-6573",
  ),
  PACMNET: (
    name: "Proceedings of the ACM on Networkng",
    short: "Proc. ACM Netw.",
    issn-print: "2834-5509",
    issn-electronic: "2834-5509",
  ),
  PACMPL: (
    name: "Proceedings of the ACM on Programming Languages",
    short: "Proc. ACM Program. Lang.",
    issn-print: "2475-1421",
    issn-electronic: "2475-1421",
    // acmart-tagged.cls: `\@ACM@screentrue` ("Using screen mode due to ...")
    screen: true,
  ),
  PACMSE: (
    name: "Proceedings of the ACM on Software Engineering",
    short: "Proc. ACM Softw. Eng.",
    issn-print: "2994-970X",
    issn-electronic: "2994-970X",
    // acmart-tagged.cls: `\@ACM@screentrue` ("Using screen mode due to ...")
    screen: true,
  ),
  POMACS: (
    name: "Proceedings of the ACM on Measurement and Analysis of Computing Systems",
    short: "Proc. ACM Meas. Anal. Comput. Syst.",
    issn-print: "2476-1249",
    issn-electronic: "2476-1249",
    // acmart-tagged.cls: `\@ACM@screentrue` ("Using screen mode due to ...")
    screen: true,
  ),
  TAAS: (
    name: "ACM Transactions on Autonomous and Adaptive Systems",
    short: "ACM Trans. Autonom. Adapt. Syst.",
    issn-print: "1556-4665",
    issn-electronic: "1556-4703",
  ),
  TACCESS: (
    name: "ACM Transactions on Accessible Computing",
    short: "ACM Trans. Access. Comput.",
    issn-print: "1936-7228",
    issn-electronic: "1936-7236",
  ),
  TACO: (
    name: "ACM Transactions on Architecture and Code Optimization",
    short: "ACM Trans. Arch. Code Optim.",
    issn-print: "1544-3566",
    issn-electronic: "1544-3973",
  ),
  TALG: (
    name: "ACM Transactions on Algorithms",
    short: "ACM Trans. Algor.",
    issn-print: "1549-6325",
    issn-electronic: "1549-6333",
  ),
  TALLIP: (
    name: "ACM Transactions on Asian and Low-Resource Language Information Processing",
    short: "ACM Trans. Asian Low-Resour. Lang. Inf. Process.",
    issn-print: "2375-4699",
    issn-electronic: "2375-4702",
  ),
  TAP: (
    name: "ACM Transactions on Applied Perception",
    short: "ACM Trans. Appl. Percept.",
    issn-print: "1544-3558",
    issn-electronic: "1544-3965",
  ),
  TCPS: (
    name: "ACM Transactions on Cyber-Physical Systems",
    short: "ACM Trans. Cyber-Phys. Syst.",
    issn-print: "2378-962X",
    issn-electronic: "2378-9638",
  ),
  TDS: (
    name: "ACM/IMS Transactions on Data Science",
    short: "ACM/IMS Trans. Data Sci.",
    issn-print: "2577-3224",
    issn-electronic: "2577-3224",
  ),
  TEAC: (
    name: "ACM Transactions on Economics and Computation",
    short: "ACM Trans. Econ. Comput.",
    issn-print: "2167-8375",
    issn-electronic: "2167-8383",
  ),
  TECS: (
    name: "ACM Transactions on Embedded Computing Systems",
    short: "ACM Trans. Embedd. Comput. Syst.",
    issn-print: "1539-9087",
    issn-electronic: "1558-3465",
  ),
  TELO: (
    name: "ACM Transactions on Evolutionary Learning and Optimization",
    short: "ACM Trans. Evol. Learn. Optim.",
    issn-print: "2688-299X",
    issn-electronic: "2688-3007",
  ),
  THRI: (
    name: "ACM Transactions on Human-Robot Interaction",
    short: "ACM Trans. Hum.-Robot Interact.",
    issn-print: "2573-9522",
    issn-electronic: "2573-9522",
  ),
  TIIS: (
    name: "ACM Transactions on Interactive Intelligent Systems",
    short: "ACM Trans. Interact. Intell. Syst.",
    issn-print: "2160-6455",
    issn-electronic: "2160-6463",
  ),
  TIOT: (
    name: "ACM Transactions on Internet of Things",
    short: "ACM Trans. Internet Things",
    issn-print: "2577-6207",
    issn-electronic: "2577-6207",
  ),
  TISSEC: (
    name: "ACM Transactions on Information and System Security",
    short: "ACM Trans. Info. Syst. Sec.",
    issn-print: "1094-9224",
    issn-electronic: "1094-9224",
  ),
  TIST: (
    name: "ACM Transactions on Intelligent Systems and Technology",
    short: "ACM Trans. Intell. Syst. Technol.",
    issn-print: "2157-6904",
    issn-electronic: "2157-6912",
  ),
  TKDD: (
    name: "ACM Transactions on Knowledge Discovery from Data",
    short: "ACM Trans. Knowl. Discov. Data.",
    issn-print: "1556-4681",
    issn-electronic: "1556-472X",
  ),
  TMIS: (
    name: "ACM Transactions on Management Information Systems",
    short: "ACM Trans. Manag. Inform. Syst.",
    issn-print: "2158-656X",
    issn-electronic: "2158-6578",
  ),
  TOCE: (
    name: "ACM Transactions on Computing Education",
    short: "ACM Trans. Comput. Educ.",
    issn-print: "1946-6226",
    issn-electronic: "1946-6226",
  ),
  TOCHI: (
    name: "ACM Transactions on Computer-Human Interaction",
    short: "ACM Trans. Comput.-Hum. Interact.",
    issn-print: "1073-0516",
    issn-electronic: "1557-7325",
  ),
  TOCL: (
    name: "ACM Transactions on Computational Logic",
    short: "ACM Trans. Comput. Logic",
    issn-print: "1529-3785",
    issn-electronic: "1557-945X",
  ),
  TOCS: (
    name: "ACM Transactions on Computer Systems",
    short: "ACM Trans. Comput. Syst.",
    issn-print: "0734-2071",
    issn-electronic: "1557-7333",
  ),
  TOCT: (
    name: "ACM Transactions on Computation Theory",
    short: "ACM Trans. Comput. Theory",
    issn-print: "1942-3454",
    issn-electronic: "1942-3462",
  ),
  TODAES: (
    name: "ACM Transactions on Design Automation of Electronic Systems",
    short: "ACM Trans. Des. Autom. Electron. Syst.",
    issn-print: "1084-4309",
    issn-electronic: "1557-7309",
  ),
  TODS: (
    name: "ACM Transactions on Database Systems",
    short: "ACM Trans. Datab. Syst.",
    issn-print: "0362-5915",
    issn-electronic: "1557-4644",
  ),
  TOG: (
    name: "ACM Transactions on Graphics",
    short: "ACM Trans. Graph.",
    issn-print: "0730-0301",
    issn-electronic: "1557-7368",
  ),
  TOIS: (
    name: "ACM Transactions on Information Systems",
    short: "ACM Trans. Inf. Syst.",
    issn-print: "1046-8188",
    issn-electronic: "1558-2868",
  ),
  TOIT: (
    name: "ACM Transactions on Internet Technology",
    short: "ACM Trans. Internet Technol.",
    issn-print: "1533-5399",
    issn-electronic: "1557-6051",
  ),
  TOMACS: (
    name: "ACM Transactions on Modeling and Computer Simulation",
    short: "ACM Trans. Model. Comput. Simul.",
    issn-print: "1049-3301",
    issn-electronic: "1558-1195",
  ),
  TOMM: (
    name: "ACM Transactions on Multimedia Computing, Communications and Applications",
    short: "ACM Trans. Multimedia Comput. Commun. Appl.",
    issn-print: "1551-6857",
    issn-electronic: "1551-6865",
  ),
  TOMPECS: (
    name: "ACM Transactions on Modeling and Performance Evaluation of Computing Systems",
    short: "ACM Trans. Model. Perform. Eval. Comput. Syst.",
    issn-print: "2376-3639",
    issn-electronic: "2376-3647",
  ),
  TOMS: (
    name: "ACM Transactions on Mathematical Software",
    short: "ACM Trans. Math. Softw.",
    issn-print: "0098-3500",
    issn-electronic: "1557-7295",
  ),
  TOPC: (
    name: "ACM Transactions on Parallel Computing",
    short: "ACM Trans. Parallel Comput.",
    issn-print: "2329-4949",
    issn-electronic: "2329-4957",
  ),
  TOPLAS: (
    name: "ACM Transactions on Programming Languages and Systems",
    short: "ACM Trans. Program. Lang. Syst.",
    issn-print: "0164-0925",
    issn-electronic: "1558-4593",
  ),
  TOPML: (
    name: "ACM Transactions on Probabilistic Machine Learning",
    short: "ACM Trans. Probab. Mach. Learn.",
    issn-print: "2836-8924",
    issn-electronic: "2836-8924",
  ),
  TOPS: (
    name: "ACM Transactions on Privacy and Security",
    short: "ACM Trans. Priv. Sec.",
    issn-print: "2471-2566",
    issn-electronic: "2471-2574",
  ),
  TORS: (
    name: "ACM Transactions on Recommender Systems",
    short: "ACM Trans. Recomm. Syst.",
    issn-print: "2770-6699",
    issn-electronic: "2770-6699",
  ),
  TOS: (
    name: "ACM Transactions on Storage",
    short: "ACM Trans. Storage",
    issn-print: "1553-3077",
    issn-electronic: "1553-3093",
  ),
  TOSEM: (
    name: "ACM Transactions on Software Engineering and Methodology",
    short: "ACM Trans. Softw. Eng. Methodol.",
    issn-print: "1049-331X",
    issn-electronic: "1557-7392",
  ),
  TOSN: (
    name: "ACM Transactions on Sensor Networks",
    short: "ACM Trans. Sensor Netw.",
    issn-print: "1550-4859",
    issn-electronic: "1550-4867",
  ),
  TQC: (
    name: "ACM Transactions on Quantum Computing",
    short: "ACM Trans. Quantum Comput.",
    issn-print: "2643-6817",
    issn-electronic: "2643-6817",
  ),
  TRETS: (
    name: "ACM Transactions on Reconfigurable Technology and Systems",
    short: "ACM Trans. Reconfig. Technol. Syst.",
    issn-print: "1936-7406",
    issn-electronic: "1936-7414",
  ),
  TSAS: (
    name: "ACM Transactions on Spatial Algorithms and Systems",
    short: "ACM Trans. Spatial Algorithms Syst.",
    issn-print: "2374-0353",
    issn-electronic: "2374-0361",
  ),
  TSC: (
    name: "ACM Transactions on Social Computing",
    short: "ACM Trans. Soc. Comput.",
    issn-print: "2469-7818",
    issn-electronic: "2469-7826",
  ),
  TSLP: (
    name: "ACM Transactions on Speech and Language Processing",
    short: "ACM Trans. Speech Lang. Process.",
    issn-print: "1550-4875",
    issn-electronic: "2329-9304",
  ),
  TWEB: (
    name: "ACM Transactions on the Web",
    short: "ACM Trans. Web",
    issn-print: "1559-1131",
    issn-electronic: "1559-114X",
  ),
  FACMP: (
    name: "ACM Just Accepted",
    short: "ACM Accepted",
    issn-print: "XXXX-XXXX",
    issn-electronic: "XXXX-XXXX",
  ),
)

#let lookup-journal(code) = {
  if code == none {
    none
  } else {
    let key = str(code)
    assert(key in journals, message: "Unknown acmJournal code: " + key)
    journals.at(key)
  }
}

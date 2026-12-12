# Part4_docs

| File | Content |
|---|---|
| `ECE284_Team_BriansGroup_Report.pdf` | final report |
| `ECE284_Team_BriansGroup_Poster.pdf` | poster (Dec 3) |
| `ECE284_Team_BriansGroup_Progress_Report.pdf` | progress report |
| `ECE284_Team_BriansGroup_FPGA_Report.pdf` | FPGA mapping of the vanilla corelet (Part 1, Step 5) |
| `FPGA_project/` | Quartus project of the baseline corelet, report files and screenshots (`results/`) |

FPGA flow: `corelet.v` on Cyclone IV GX EP4CGX150DF31I7AD, Quartus Prime 19.1, slow 1200 mV 100 °C corner, 20 % toggle rate.

| Total operations | Fmax | GOPs/s | Core dynamic thermal power | TOPs/W |
|---|---|---|---|---|
| 128 / cycle | 113.02 MHz | 14.47 | 354.69 mW | 0.0408 |

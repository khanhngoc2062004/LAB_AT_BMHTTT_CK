# Demo cuối kỳ
1. cd ~/final_security; ruby --version
2. sha256sum -c logs/input_sha256.txt
3. sha256sum -c logs/qualitative_baseline_sha256.txt
4. sha256sum -c logs/phase07_final_sha256.txt
5. cat results/qualitative/phase07_final/scenario_summary.csv
6. cat results/qualitative/phase07_final/sensitivity.csv
7. cat results/qualitative/phase07_final/theme_groups.csv
8. find results/charts -name '*.svg' | wc -l
9. explorer.exe "$(wslpath -w "$HOME/final_security/results/charts")"
Trình bày RQ1, RQ2 và giới hạn theo paper_comparison_final.md. Không tuyên bố kiểm định SDT hoặc tái lập đầy đủ.

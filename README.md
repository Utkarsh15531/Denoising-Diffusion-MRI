# Denoising-Diffusion-MRI

Implementation of diffusion model for MRI denoising using deep learning approaches.

## Environment Setup
```bash
conda env create -f environment.yml
conda activate ddm2
```

## Project Structure
- `config/`: Configuration files for training
- `model/`: Model architecture implementation
- `data/`: Data handling and preprocessing
- `experiments/`: Training logs and results

## Usage
```bash
python3 sample.py -c config/hardi_150.json
```
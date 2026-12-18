const { NestFactory } = require('@nestjs/core');
const { AppModule } = require('./dist/app.module');
const { AnalysesService } = require('./dist/modules/analyses/analyses.service');

async function fix() {
  const app = await NestFactory.createApplicationContext(AppModule);
  const service = app.get(AnalysesService);
  
  // Analizi DB'den çek
  const analysis = await service.getAnalysisById('fd8baf22-cd17-43f8-8ec3-8b07e738d5b3');
  console.log("Evaluating:", analysis.title);
  
  await service.evaluateAnalysisWithAI(analysis);
  console.log("Done!");
  
  await app.close();
}
fix().catch(console.error);

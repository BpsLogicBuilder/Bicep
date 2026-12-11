using AutoMapper;
using AutoMapper.Extensions.ExpressionMapping;
using Contoso.BSL.AutoMapperProfiles;
using Contoso.Contexts;
using Contoso.Repositories;
using Contoso.Stores;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using SqlServerMigrationConsole;
using System;

IConfigurationRoot config = new ConfigurationBuilder()
                .AddEnvironmentVariables()
                .Build();

IServiceProvider serviceProvider = new ServiceCollection().AddDbContext<MigrationContext>
    (
        options =>
        options.UseSqlServer(config.GetConnectionString("DefaultConnection")), ServiceLifetime.Transient
    )
    .AddDbContext<SchoolContext>
    (
        options =>
        options.UseSqlServer(config.GetConnectionString("DefaultConnection")), ServiceLifetime.Transient
    )
    .AddTransient<ISchoolStore, SchoolStore>()
    .AddTransient<ISchoolRepository, SchoolRepository>()
    .AddSingleton<AutoMapper.IConfigurationProvider>(ConfigurationHelper.GetMapperConfiguration(cfg => cfg.AddMaps(typeof(SchoolProfile).Assembly)))
    .AddTransient<IMapper>(sp => new Mapper(sp.GetRequiredService<AutoMapper.IConfigurationProvider>(), sp.GetService))
    .BuildServiceProvider();

using MigrationContext context = serviceProvider.GetRequiredService<MigrationContext>();
await context.Database.MigrateAsync();
await context.Database.EnsureCreatedAsync();
await DatabaseSeeder.Seed_Database(serviceProvider.GetRequiredService<ISchoolRepository>());
